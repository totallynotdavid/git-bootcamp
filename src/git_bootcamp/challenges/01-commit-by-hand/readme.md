# A commit without git add or git commit

Make a commit using only plumbing commands. You may not use `git add` or
`git commit`. The checker reads the reflog of `main`, so it can tell if you
used `git commit`.

The commit must meet these conditions:

- It is on `main` and has no parents.
- It contains `hello.txt` with the line `hello world`.
- It contains `data/position.csv` with these three lines:

  ```
  t,x
  0,0
  1,4.9
  ```

- Its message is `First commit without porcelain`.

Start with:

```sh
bootcamp start 01
cd 01-commit-by-hand
```

Run `bootcamp check` inside the challenge directory to check your work.

## Tools

| Command | What it does |
| --- | --- |
| `git hash-object -w --stdin` | stores a blob and prints its hash |
| `git update-index --add --cacheinfo MODE,HASH,PATH` | puts a blob in the index |
| `git write-tree` | turns the index into trees |
| `git commit-tree TREE` | makes a commit with the message read from standard input |
| `git update-ref refs/heads/main HASH` | moves the branch |

After each step, look in `.git/objects` and run `git cat-file -p` on the hash
you got. Extra question: how many objects are there at the end, and why?
