# Bisect: which commit broke the simulation

`simulate.py` integrates a harmonic oscillator and exits with an error when the
energy drifts more than 1e-3. At the tip of `main` it fails. At the first
commit it worked. There are 40 commits and every one changes `simulate.py`.

Find the first bad commit and write its hash in `answer.txt`.

Start with:

```sh
bootcamp start 06
cd 06-bisect
python simulate.py
```

## Hints

- `git bisect start`, then `git bisect bad` and `git bisect good HASH`.
- `git bisect run python simulate.py` runs the search for you, because the
  script already exits with 0 when all is well and with 1 when it fails.
- Count how many steps git needed for 40 commits. Compare with log2(40).
- Always finish with `git bisect reset`.
- In git's source, `find_bisection` in `bisect.c` picks the commit that splits
  the range into two halves.
