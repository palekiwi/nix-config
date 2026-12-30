import base64
import json
import os
import sys
import time

from mitmproxy import http

with open(os.environ["AGENT_PROXY_RULES"]) as _fh:
    RULES = json.load(_fh)

def _read_secret(path: str) -> str:
    try:
        with open(path) as fh:
            return fh.read().strip()
    except FileNotFoundError:
        return ""

def _reload_secret(rule: dict) -> None:
    try:
        st = os.stat(rule["secret_file"])
        version = (st.st_ino, st.st_mtime_ns)
        if version != rule["secret_version"]:
            rule["secret"] = _read_secret(rule["secret_file"])
            rule["secret_version"] = version
    except OSError:
        rule["secret"], rule["secret_version"] = "", None

for _rule in RULES:
    _rule["hosts"] = set(_rule["hosts"])
    _rule["header"] = _rule["header"].lower()
    if _rule.get("methods") is not None:
        _rule["methods"] = {m.upper() for m in _rule["methods"]}
    _rule["secret_version"] = None
    if _rule["reload"]:
        _reload_secret(_rule)
    else:
        _rule["secret"] = _read_secret(_rule["secret_file"])


def _log(event: dict) -> None:
    event["ts"] = round(time.time(), 3)
    sys.stdout.write(json.dumps(event) + "\n")
    sys.stdout.flush()


def _swap_authorization(value: str, rule: dict) -> tuple[str, str | None]:
    placeholder, secret = rule["placeholder"], rule["secret"]
    scheme, _, cred = value.partition(" ")
    if scheme.lower() in ("bearer", "token") and cred == placeholder:
        return "ok", f"{scheme} {secret}"
    decoded = ""
    if scheme.lower() == "basic":
        try:
            decoded = base64.b64decode(cred, validate=True).decode()
        except ValueError:
            decoded = ""
        user, sep, password = decoded.partition(":")
        if sep and password == placeholder:
            # Rules with basic_user (Atlassian service account) replace the client's user; others keep it.
            swapped = f"{rule.get('basic_user') or user}:{secret}".encode()
            return "ok", f"{scheme} {base64.b64encode(swapped).decode()}"
    if placeholder in value or placeholder in decoded:
        return "malformed", None
    return "none", None


def _swap(value: str, rule: dict) -> tuple[str, str | None]:
    if rule["header"] == "authorization":
        return _swap_authorization(value, rule)
    if value == rule["placeholder"]:
        return "ok", rule["secret"]
    if rule["placeholder"] in value:
        return "malformed", None
    return "none", None


def _method_allowed(flow: http.HTTPFlow, rule: dict) -> bool:
    methods = rule.get("methods")
    return methods is None or flow.request.method.upper() in methods


def _path_allowed(flow: http.HTTPFlow, rule: dict) -> bool:
    prefixes = rule.get("paths")
    if prefixes is None:
        return True
    path = flow.request.path.split("?", 1)[0].split("#", 1)[0]
    lowered = path.lower()
    if "\\" in path or any(e in lowered for e in ("%2e", "%2f", "%5c")):
        return False
    if any(seg in (".", "..") for seg in path.split("/")) or "//" in path:
        return False
    return any(path == p or path.startswith(p.rstrip("/") + "/")
               for p in prefixes)


def _target(flow: http.HTTPFlow) -> str:
    return flow.request.host.lower().rstrip(".")


def _authority_consistent(flow: http.HTTPFlow, host: str) -> bool:
    if flow.request.scheme != "https" or flow.request.port != 443:
        return False
    header = (flow.request.host_header or "").lower().rstrip(".")
    if header not in (host, f"{host}:443"):
        return False
    sni = (flow.client_conn.sni or "").lower().rstrip(".")
    return sni == host


def _deny(flow: http.HTTPFlow, rule: str, where: str, reason: str) -> None:
    _log({"event": "placeholder_blocked", "rule": rule,
          "host": _target(flow), "where": where, "reason": reason})
    flow.metadata["agent_proxy_blocked"] = True
    flow.response = http.Response.make(
        403, b"placeholder not allowed\n", {"content-type": "text/plain"})


def _placeholder_outside_rule_header(flow: http.HTTPFlow,
                                     rules: list) -> tuple | None:
    for rule in rules:
        marker = rule["placeholder"]
        for name, value in flow.request.headers.items(multi=True):
            if name.lower() != rule["header"] and marker in value:
                return rule["name"], f"header:{name.lower()}"
        if marker in flow.request.url:
            return rule["name"], "url"
    return None


def http_connect(flow: http.HTTPFlow) -> None:
    _log({"event": "connect", "client": flow.client_conn.peername[0],
          "host": flow.request.host, "port": flow.request.port})


def requestheaders(flow: http.HTTPFlow) -> None:
    if flow.response is not None:
        return
    host = _target(flow)
    rules = [r for r in RULES if host in r["hosts"]]
    found = _placeholder_outside_rule_header(flow, rules)
    if found:
        _deny(flow, found[0], found[1], "outside_rule_header")
        return
    for rule in rules:
        if rule["reload"]:
            _reload_secret(rule)
        header = rule["header"]
        where = f"header:{header}"
        values = flow.request.headers.get_all(header)
        swaps = [_swap(v, rule) for v in values]
        if all(status == "none" for status, _ in swaps):
            continue
        if len(values) > 1:
            _deny(flow, rule["name"], where, "multiple")
            return
        status, swapped = swaps[0]
        if status == "malformed":
            _deny(flow, rule["name"], where, "malformed")
            return
        if not _authority_consistent(flow, host):
            _deny(flow, rule["name"], where, "authority")
            return
        if not _method_allowed(flow, rule):
            _deny(flow, rule["name"], where, "method")
            return
        if not _path_allowed(flow, rule):
            _deny(flow, rule["name"], where, "path")
            return
        if not rule["secret"]:
            _deny(flow, rule["name"], where, "no_secret")
            return
        flow.request.headers[header] = swapped
        flow.request.headers.pop("accept-encoding", None)
        flow.metadata["agent_proxy_rule"] = rule["name"]
        flow.metadata["agent_proxy_redact"] = _redactions(rule, swapped)
        return


def _redactions(rule: dict, header: str) -> list[bytes]:
    values = [rule["secret"], header.partition(" ")[2]]
    return [v.encode() for v in values if v]


def _redact(data: bytes, secrets: list[bytes]) -> bytes:
    for secret in secrets:
        data = data.replace(secret, b"[redacted]")
    return data


def _redacting_stream(secrets: list[bytes]):
    keep = max(len(s) for s in secrets) - 1
    tail = b""

    def stream(chunk: bytes) -> bytes:
        nonlocal tail
        if not chunk:
            out, tail = _redact(tail, secrets), b""
            return out
        data = _redact(tail + chunk, secrets)
        tail = data[-keep:] if keep > 0 else b""
        return data[:len(data) - len(tail)]

    return stream


def responseheaders(flow: http.HTTPFlow) -> None:
    secrets = flow.metadata.get("agent_proxy_redact")
    if not secrets:
        return
    flow.response.headers.fields = tuple(
        (name, _redact(value, secrets))
        for name, value in flow.response.headers.fields)
    flow.response.stream = _redacting_stream(secrets)


def response(flow: http.HTTPFlow) -> None:
    _log({"event": "response", "client": flow.client_conn.peername[0],
          "method": flow.request.method, "host": _target(flow),
          "path": flow.request.path.split("?", 1)[0],
          "status": flow.response.status_code,
          "injected": flow.metadata.get("agent_proxy_rule"),
          "origin": "proxy" if flow.metadata.get("agent_proxy_blocked")
          else "upstream"})
