#!/bin/bash
# Run every testcase in pat.list with Icarus Verilog (pass/fail only, no coverage).
# Usage: bash run_iverilog.sh
cd "$(dirname "$0")" || exit 1
mkdir -p iv_build
cd iv_build || exit 1

fail=0
for t in $(tr -d '\r' < ../pat.list | sed '/\/\//d'); do
    cp "../../testcases/$t.v" run_test.v
    if iverilog -g2012 -I . -o "$t.vvp" ../../rtl/*.v ../../tb/test_bench.v &&
       vvp "$t.vvp" > "$t.log" && grep -q "Test_result:.*PASSED" "$t.log"; then
        echo "PASSED  $t"
    else
        echo "FAILED  $t  (see iv_build/$t.log)"
        fail=1
    fi
done
exit $fail
