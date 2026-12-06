if [ "${SERVICE_RESULT:-}" = success ]; then
  exit 0
fi

timer=$1

systemctl --user stop "$timer"
notify-send \
  --app-name="Agent egress proxy" \
  --urgency=critical \
  --expire-time=0 \
  -- \
  "GCP proxy token refresh failed" \
  "Periodic refresh stopped. Log in to the spabreaks gcloud config to resume."
