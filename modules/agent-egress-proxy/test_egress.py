import base64
import json
import os
import tempfile

# egress reads AGENT_PROXY_RULES at import time; an empty rule list is enough.
with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as _fh:
    json.dump([], _fh)
os.environ["AGENT_PROXY_RULES"] = _fh.name
try:
    import egress
finally:
    os.unlink(_fh.name)
    del os.environ["AGENT_PROXY_RULES"]

PLACEHOLDER = "SANDBOX-PLACEHOLDER-atlassian"


def make_rule(basic_user=None):
    return {"placeholder": PLACEHOLDER, "secret": "token",
            "basic_user": basic_user}


def basic(user, password):
    return "Basic " + base64.b64encode(f"{user}:{password}".encode()).decode()


def test_basic_user_replaces_guest_user():
    assert egress._swap_authorization(
        basic("guest", PLACEHOLDER), make_rule("bot@example.com")
    ) == ("ok", basic("bot@example.com", "token"))


def test_without_basic_user_keeps_guest_user():
    assert egress._swap_authorization(
        basic("guest", PLACEHOLDER), make_rule()
    ) == ("ok", basic("guest", "token"))


def test_wrong_password_not_swapped():
    assert egress._swap_authorization(
        basic("guest", "other"), make_rule("bot@example.com")
    ) == ("none", None)


def test_placeholder_as_user_is_malformed():
    assert egress._swap_authorization(
        basic(PLACEHOLDER, "other"), make_rule("bot@example.com")
    ) == ("malformed", None)


def test_bearer_unchanged_with_basic_user():
    assert egress._swap_authorization(
        f"Bearer {PLACEHOLDER}", make_rule("bot@example.com")
    ) == ("ok", "Bearer token")
