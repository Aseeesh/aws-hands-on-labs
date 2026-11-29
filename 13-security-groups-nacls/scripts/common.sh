# Shared settings and helpers. Source this file; don't run it.
export AWS_REGION="${AWS_REGION:-ap-southeast-2}" AWS_PAGER=""
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE="$HERE/.state"
save() { echo "$1=$2" >> "$STATE"; }
tags() { echo "ResourceType=$1,Tags=[{Key=Name,Value=$2},{Key=Project,Value=aws-hands-on-labs},{Key=Lab,Value=13}]"; }
# Your public IP as a /32. Only this address is ever allowed in.
my_cidr() {
  local ip; ip=$(curl -fsS --max-time 10 https://checkip.amazonaws.com | tr -d '[:space:]')
  [[ "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || { echo "Could not find your public IPv4 address" >&2; return 1; }
  echo "$ip/32"
}
