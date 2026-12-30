#!/usr/bin/env bash
# shellcheck source=/dev/null
source "${GREETING_LIB:-$(dirname "${BASH_SOURCE[0]}")/lib/greeting.sh}"
greeting
