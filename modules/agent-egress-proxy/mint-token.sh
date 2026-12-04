dir=$1
name=$2
account=$3
scopes=${4:-}

args=(--impersonate-service-account="$account")
if [ -n "$scopes" ]; then
  args+=(--scopes="$scopes")
fi

token=$(gcloud auth print-access-token "${args[@]}")
if [ -z "$token" ]; then
  echo "empty token for $name" >&2
  exit 1
fi

tmp=$(mktemp "$dir/.$name.XXXXXX")
printf '%s\n' "$token" >"$tmp"
chmod 0640 "$tmp"
mv -f "$tmp" "$dir/$name"
echo "refreshed $name"
