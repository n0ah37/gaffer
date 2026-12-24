#!/bin/zsh
# Each short form must give what Apple gives for the written-out number; everything else must match Apple.
cd ${0:h:h}
short=("30K usd cny" "30K usd cad" "5B cad cny" "1.5m usd to cny" "30k usd cny" "2T jpy usd" "30 K usd in cny")
long=("30000 usd cny" "30000 usd cad" "5000000000 cad cny" "1500000 usd to cny" "30000 usd cny" "2000000000000 jpy usd" "30000 usd in cny")
same=("30 usd cny" "300 K to C" "5 m to ft" "5 mb to gb" "30K usd" "2+2" "safari")
apple=("${(@f)$(bin/engine_test $long $same)}")
patched=("${(@f)$(GAFFER=suffixes DYLD_INSERT_LIBRARIES=$PWD/bin/gaffer.dylib bin/engine_test $short $same)}")
typed=($short $same); failures=0
for i in {1..$#typed}; do
  verdict=ok; [[ -n $apple[i] && $apple[i] == $patched[i] ]] || { verdict=FAIL; ((failures++)) }
  printf '%-4s %-18s %-40s Apple: %s\n' $verdict "$typed[i]" "$patched[i]" "$apple[i]"
done
echo "engine: $#typed queries, $failures failures"
exit $((failures > 0))
