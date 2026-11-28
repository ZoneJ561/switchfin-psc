#!/bin/sh
. "$(dirname "$0")/../../Autobleem/rc/app_env.sh"
cd "$AB_APP_DIR" || exit 1
log_dir="${AB_LOG_DIR:-$AB_APP_DIR}"
mkdir -p "$log_dir"
exec "$AB_APP_EXEC" "$@" >>"$log_dir/switchfin-psc-probe.log" 2>&1
