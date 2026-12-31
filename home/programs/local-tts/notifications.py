import html
import json
import math
import re
import unicodedata
import urllib.request

SOURCES = ("interactive", "headless")
RESPONSE_KINDS = ("needs_action", "done", "info")
URGENCIES = ("normal", "critical")


def label(value, limit=80):
    if not isinstance(value, str):
        return ""
    text = " ".join(
        "".join(
            c if not unicodedata.category(c).startswith("C") else " " for c in value
        ).split()
    )
    return text[:limit]


def lines(value, limit=256):
    if not isinstance(value, str):
        return ""
    return "\n".join(filter(None, (label(line, limit) for line in value.split("\n"))))[
        :limit
    ]


def duration(ms):
    if type(ms) not in (int, float) or not math.isfinite(ms) or ms < 0:
        return ""
    seconds = int(ms // 1000)
    hours, rest = divmod(seconds, 3600)
    minutes, seconds = divmod(rest, 60)
    if hours:
        return f"{hours}h{minutes:02d}m"
    if minutes:
        return f"{minutes}m{seconds:02d}s"
    return f"{seconds}s"


def last_segment(value):
    return label(value).rstrip("/").rsplit("/", 1)[-1].strip()


def task_of(body):
    slug = last_segment(body.get("active_task"))
    return slug.removesuffix(".md")


def agent_of(body):
    return label(body.get("agent"))


def status_of(body):
    status = []
    if body.get("aborted") is True:
        status.append("aborted")
    if (
        body.get("errored") is True
        or body.get("error")
        or body.get("state") == "error"
        or body.get("stopReason") == "error"
    ):
        status.append("error")
    return status


def response_of(body):
    kind = body.get("response_kind")
    if kind not in RESPONSE_KINDS:
        return None, 0
    questions = body.get("questions")
    if type(questions) is not int or questions < 0:
        questions = 0
    return kind, questions


def response_label(body):
    kind, questions = response_of(body)
    if kind == "needs_action":
        if questions:
            return f"needs action · {questions} question{'s' if questions != 1 else ''}"
        return "needs action"
    return kind


def needs_action(body):
    return not status_of(body) and response_of(body)[0] == "needs_action"


def is_interactive(body):
    return (
        body.get("session_kind", "interactive") == "interactive"
        # publishers older than session_kind mark headless runs only with agent
        and "agent" not in body
    )


def notification(subject, body):
    sid = body.get("sid")
    if (
        body.get("v") != 1
        or body.get("kind") != "settled"
        or not isinstance(sid, str)
        or not sid
        or len(sid) > 512
        or subject != f"agent.evt.{re.sub(r'[^A-Za-z0-9_=-]', '_', sid)}.settled"
        or not isinstance(body.get("host"), str)
        or type(body.get("aborted")) is not bool
    ):
        raise ValueError("invalid settled event")
    status = ", ".join(status_of(body)) or response_label(body) or "idle"
    if "agent" in body:
        source = "headless"
        name = agent_of(body) or label(sid)
        parts = [f"── {status}"]
    else:
        source = "interactive"
        name = (
            label(body.get("tmux_window"))
            or label(body.get("session_name"))
            or last_segment(body.get("context"))
            or label(body.get("context_title"))
            or label(sid)
        )
        tmux_session = label(body.get("tmux_session"))
        task = task_of(body)
        parts = [
            f"task: {task}" if task else "",
            label(body.get("session_description")),
            f"── {status} · {tmux_session}" if tmux_session else f"── {status}",
        ]
    result = {
        "summary": name[:100],
        "body": "\n".join(filter(None, parts))[:256],
        "source": source,
    }
    if needs_action(body):
        result["urgency"] = "critical"
    return result


def valid(summary, text):
    return (
        isinstance(summary, str)
        and label(summary, 100) != ""
        and len(summary) <= 100
        and isinstance(text, str)
        and len(text) <= 256
    )


def notification_key(body):
    key = body.get("key")
    if key is None:
        return None
    if not isinstance(key, str) or not key or len(key) > 512:
        raise ValueError("invalid notification key")
    return key


def notify_argv(executable, body, icons=None, expire_time_ms=8000, replace_id=None):
    summary = body.get("summary")
    text = body.get("body")
    source = body.get("source")
    urgency = body.get("urgency", "normal")
    if (
        not valid(summary, text)
        or source not in (None, *SOURCES)
        or urgency not in URGENCIES
    ):
        raise ValueError("invalid notification")
    keyed = notification_key(body) is not None
    icon = (icons or {}).get(source)
    return [
        executable,
        "--app-name=Agent controller",
        f"--urgency={urgency}",
        f"--expire-time={0 if source == 'interactive' else expire_time_ms}",
        *([f"--icon={icon}"] if icon else []),
        *(["--print-id"] if keyed else []),
        *([f"--replace-id={replace_id}"] if keyed and replace_id else []),
        "--",
        html.escape(label(summary, 100)),
        html.escape(lines(text, 256)),
    ]


def gotify_message(body):
    title = body.get("title")
    message = body.get("message")
    priority = body.get("priority")
    if (
        not valid(title, message)
        or type(priority) is not int
        or not 0 <= priority <= 10
    ):
        raise ValueError("invalid gotify message")
    return {
        "title": label(title, 100),
        "message": lines(message, 256),
        "priority": priority,
    }


def gotify_token(path):
    with open(path, encoding="utf-8") as file:
        text = file.read(4096)
    token = next((line.strip() for line in text.splitlines() if line.strip()), "")
    if token.startswith("GOTIFY_TOKEN="):
        token = token.split("=", 1)[1].strip().strip("'\"")
    if not re.fullmatch(r"[A-Za-z0-9._~-]{1,256}", token):
        raise ValueError("invalid gotify token file")
    return token


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None


def post_gotify(url, token_file, message, timeout=3):
    request = urllib.request.Request(
        url.rstrip("/") + "/message",
        data=json.dumps(message).encode(),
        headers={
            "Content-Type": "application/json",
            "X-Gotify-Key": gotify_token(token_file),
        },
        method="POST",
    )
    opener = urllib.request.build_opener(urllib.request.ProxyHandler({}), NoRedirect)
    with opener.open(request, timeout=timeout) as response:
        return response.status
