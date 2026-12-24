"""Round 1 at rest against today's reference readings; exit 1 beyond 0.2 ms."""
import sys; sys.dont_write_bytecode = True
import analyse as a
ref = {"painter": (11.14, 7.48, 6.91), "canvas": (2.18, 1.63, 2.17), "none": (.69, .69, .69)}
bad = 0
for r, v in ref.items():
    for sc, w in zip(a.SC, v):
        m = a.gpu(1, "rest", r, sc)["mean"]; bad |= abs(m - w) > .2
        print(f"{r:8} {sc:11} {m:.3f} reference {w} difference {m-w:+.3f}")
sys.exit(bad)
