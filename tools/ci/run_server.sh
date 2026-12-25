#!/bin/bash
set -euo pipefail
EXIT_CODE=0

tools/deploy.sh ci_test
mkdir ci_test/config

#test config
cp tools/ci/ci_config.txt ci_test/config/config.txt

cd ci_test
DreamDaemon shiptest.dmb -close -trusted -verbose -params "log-directory=ci" > >(tee dreamdaemon_output.log) 2>&1 &
dreamdaemon_pid=$!

# Write results and then stop if it hangs
finished_at=""
while kill -0 "$dreamdaemon_pid" 2>/dev/null; do
	if [ -z "$finished_at" ] && { [ -f data/logs/ci/clean_run.lk ] || grep -q "Test run failed!" dreamdaemon_output.log; }; then
		finished_at=$SECONDS
	fi
	if [ -n "$finished_at" ] && (( SECONDS - finished_at > 30 )); then
		echo "DreamDaemon did not exit 30 seconds after the test run finished, stopping it."
		kill -9 "$dreamdaemon_pid" 2>/dev/null || true
		break
	fi
	sleep 1
done
wait "$dreamdaemon_pid" || EXIT_CODE=$?

cd ..
cat ci_test/data/logs/ci/clean_run.lk
