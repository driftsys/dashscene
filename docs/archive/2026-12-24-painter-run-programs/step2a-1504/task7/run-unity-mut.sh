cd "$(dirname "$0")"
for n in C-band-and-snap-kernels E-one-box-vertex-reads-no-clip-box E-location-parser-finds-nothing E-one-box-sets-not-compiled R-readback-skips-a-class-material R-readback-skips-a-text-material R-one-box-runs-draw-with-the-loop-material R-clip-fixture-not-staged R-kind-probe-refusals R-clip-probe-refusals R-clip-node-not-found; do
 while pgrep -f 'Unity.app/Contents/MacOS/Unity' >/dev/null; do sleep 5; done
 python3 mutate.py mut/unity.log $n || exit 1
done; echo ALLDONE
