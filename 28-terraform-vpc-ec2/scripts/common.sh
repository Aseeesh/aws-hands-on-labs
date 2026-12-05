# Shared settings. Source this file; don't run it.
export AWS_REGION="${AWS_REGION:-ap-southeast-2}" AWS_PAGER="" TF_IN_AUTOMATION=1
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF="${TF:-terraform}"
tf() { "$TF" -chdir="$HERE/../iac" "$@"; }
# Only your current public IP is allowed in.
ip=$(curl -fsS --max-time 10 https://checkip.amazonaws.com | tr -d '[:space:]')
[[ "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || { echo "Could not find your public IPv4 address" >&2; exit 1; }
export TF_VAR_allowed_cidr="$ip/32"
