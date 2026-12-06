if [ "${SERVICE_RESULT:-}" = success ]; then
  exit 0
fi

timer=$1
path=$2

if [ "${TRIGGER_UNIT:-}" = "$path" ]; then
  exit 0
fi

systemctl --user stop "$timer"
notify-send \
  --app-name="Agent egress proxy" \
  --urgency=critical \
  --expire-time=0 \
  -- \
  "GCP proxy token refresh failed" \
  "Periodic refresh stopped. Log in to the spabreaks gcloud config to resume."
