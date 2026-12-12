layout_uv() {
  watch_file pyproject.toml uv.lock .python-version

  local venv="$PWD/.venv"
  if [[ ! -x "$venv/bin/python" || ( -f uv.lock && uv.lock -nt "$venv" ) ]]; then
    if [[ -f uv.lock ]]; then
      uv sync --frozen || log_error "layout_uv: uv sync --frozen failed"
    else
      uv sync || log_error "layout_uv: uv sync failed"
    fi
    [[ -d "$venv" ]] && touch "$venv"
  fi

  if [[ -d "$venv" ]]; then
    export VIRTUAL_ENV="$venv"
    PATH_add "$venv/bin"
  fi
}
