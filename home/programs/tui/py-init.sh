set -euo pipefail

usage() {
  echo "usage: py-init <name> [--python <version>]" >&2
  exit 2
}

[[ $# -ge 1 ]] || usage
name="$1"
shift
python_version="3.14"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --python) python_version="${2:?}"; shift 2 ;;
    *) usage ;;
  esac
done

[[ -e "$name" ]] && { echo "py-init: $name already exists" >&2; exit 1; }

uv init --package --python "$python_version" "$name"
cd "$name"
uv add --dev ruff basedpyright pytest

cat >>pyproject.toml <<'EOF'

[tool.uv]
default-groups = ["dev"]

[tool.ruff]
line-length = 120

[tool.ruff.lint]
select = ["E", "F", "W", "B", "I"]

[tool.basedpyright]
typeCheckingMode = "standard"

[tool.pytest.ini_options]
testpaths = ["tests"]
EOF

mkdir -p tests
cat >tests/test_import.py <<EOF
import ${name//-/_}


def test_import() -> None:
    assert ${name//-/_}.__name__ == "${name//-/_}"
EOF

cat >.envrc <<'EOF'
watch_file uv.lock
source .venv/bin/activate
EOF

cat >Taskfile.yml <<'EOF'
version: "3"

tasks:
  check:
    desc: Lint, format check, type check and tests
    cmds:
      - uv run ruff check
      - uv run ruff format --check
      - uv run basedpyright
      - uv run pytest -q

  fmt:
    desc: Format and fix imports
    cmds:
      - uv run ruff check --fix --select I
      - uv run ruff format
EOF

grep -qx '.venv' .gitignore 2>/dev/null || echo '.venv' >>.gitignore

uv run ruff format >/dev/null
uv sync

if command -v direnv >/dev/null; then
  direnv allow
fi

echo "py-init: created $name"
