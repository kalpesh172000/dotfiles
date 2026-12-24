#!/usr/bin/env bash
# Razorpay MCP for Claude Code: TEST MODE and READ-ONLY only.
# Keys come from ~/.config/razorpay-mcp/test.env (chmod 600). A key that is not rzp_test_ is refused.
set -euo pipefail
ENV_FILE="$HOME/.config/razorpay-mcp/test.env"
[ -f "$ENV_FILE" ] || { echo "razorpay-mcp: $ENV_FILE is missing" >&2; exit 1; }
set -a; . "$ENV_FILE"; set +a
case "${RAZORPAY_KEY_ID:-}" in
  rzp_test_*) ;;
  *) echo "razorpay-mcp: refusing to start: RAZORPAY_KEY_ID must be a test key (rzp_test_...)" >&2; exit 1 ;;
esac
[ -n "${RAZORPAY_KEY_SECRET:-}" ] || { echo "razorpay-mcp: RAZORPAY_KEY_SECRET is empty" >&2; exit 1; }
exec docker run --rm -i -e RAZORPAY_KEY_ID -e RAZORPAY_KEY_SECRET --entrypoint sh razorpay/mcp:latest -c './razorpay-mcp-server stdio --read-only --key "$RAZORPAY_KEY_ID" --secret "$RAZORPAY_KEY_SECRET"'
