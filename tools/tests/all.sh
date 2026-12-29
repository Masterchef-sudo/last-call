#!/bin/bash
# all.sh <project> [test ...]: every test one after another, one line each, a count at the end. Whole logs: /tmp/w/all/<test>.log
P=$1; shift; D=$P/tools/tests; O=${ALLLOG:-/tmp/w/all}; mkdir -p $O; rm -f $O/*.log
QUICK="rules_all rats cards_rules ev items menu_test glass night gift_save continue fates hover blackjack small regulars testmode_test bar24"
LONG="playtest pace ending save_all ui_overlap walk soak monkey"
bad=0; n=0; t0=$(date +%s)
for t in ${@:-$QUICK $LONG}; do
  s=$(date +%s); $D/play.sh $P $t > $O/$t.log 2>&1; c=$?; n=$((n + 1)); [ $c -ne 0 ] && bad=$((bad + 1))
  printf '%-14s %5s s   %s\n' $t $(($(date +%s) - s)) "$(tail -1 $O/$t.log)"
  [ $c -ne 0 ] && grep -E "SCRIPT ERROR|^FAIL |STUCK|HANG|Parse Error" $O/$t.log | sort | uniq -c | sort -rn | head -${SHOW:-6} | cut -c1-260 | sed 's/^/      /'
done
echo "ALL: $n tests, $((n - bad)) ok, $bad failed, $((($(date +%s) - t0) / 60)) min"
[ $bad -eq 0 ]
