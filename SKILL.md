---
name: python-build
description: >
  Develop a downstream python-build package (Makefile includes Makefile.base or
  Makefile.tool). Use when running make test, lint, cover, or commit; adding
  tests; changing that Makefile; adding or upgrading a dependency; asked for a
  profile-guided optimization loop, a simplification loop, or the pre-publish
  work (preparing a release); and after any meaningful code change. Do not use
  when editing the python-build repository itself.
---

# python-build (downstream)

This skill is the build workflow for **packages that include** python-build. Package-specific behavior stays in the consumer `CLAUDE.md`. Human reference for every target and variable is python-build's [README](https://github.com/craigahobbs/python-build#readme) - `README.md` beside this skill in a python-build checkout. Do not use this skill when changing `Makefile.base` / `Makefile.tool` themselves — that is python-build's `CLAUDE.md`.

A package's `CLAUDE.md` says where to load this file from - `.claude/skills/python-build/SKILL.md` in a package made by the python-build Creator, which bundles it; otherwise `../python-build/SKILL.md` if that file exists, or [https://raw.githubusercontent.com/craigahobbs/python-build/main/SKILL.md](https://raw.githubusercontent.com/craigahobbs/python-build/main/SKILL.md). If none is available, `make help` and the consumer `Makefile` are enough for day-to-day work; do not invent a second toolchain.

## Responsible Maintenance

A python-build package follows [Responsible Maintenance](https://craigahobbs.github.io/responsible-maintenance/) by default: 100% unit test coverage, minimal total dependencies, pedantic static analysis, and no unused code. The build enforces what it can; the rest is yours. When the Responsible Maintenance skill ([SKILL.md](https://craigahobbs.github.io/responsible-maintenance/SKILL.md)) is available, follow it too - this section is how its rules are carried out here.

- **100% coverage** - branch coverage of all of the project's Python (tests included), whatever folder it's in. Every change ships with the tests that cover it, and those tests assert on results. `make cover` checks only `src/` by default, so Python goes there - a script or a tool is a module in `src/` with its tests. Give every folder of Python in `src/` an `__init__.py`: without one, `make cover` doesn't report the folder's files that no test imports. When code must be in another folder, add that folder to `COVERAGE_ARGS` in the Makefile, in the same change that adds the code: `COVERAGE_ARGS := $(COVERAGE_ARGS) --source src/,tools/`, after the include (only the last `--source` counts, so name `src/` too). With `UNITTEST_PARALLEL`, it's `UNITTEST_PARALLEL_COVERAGE_ARGS := $(UNITTEST_PARALLEL_COVERAGE_ARGS) --coverage-source=tools/`. Leave out only generated or copied-in files, with a comment that says why, and Sphinx's configuration, `doc/conf.py`.
- **Total dependencies** - a dependency is everything it installs, not the one name in `pyproject.toml`; a sub-dependency carries most of the same risks as a direct one. Keep `[project].dependencies` empty or close to it, and `TESTS_REQUIRE` likewise. Before proposing a dependency, run `python3 -m pip install --dry-run --ignore-installed <package>` and give the user the number of packages it would install. Never add one silently.
- **Portable builds** - the build runs on Linux, macOS, and Windows (MSYS2), the platforms [setup](https://craigahobbs.github.io/setup/) prepares. A Makefile recipe may use Make, a POSIX shell and its core utilities, git, Python, and what `make` installs - never a web browser (headless Chrome, for example), an image or document converter, a Homebrew or apt package, or a command or option that only one operating system has (`open`, `pbcopy`, BSD `sed -i ''`). A program the build doesn't install is a dependency that nothing pins or installs, and build machines often lack it. Do that work in a Python script in the package, run with the venv's Python and tested like the rest. If a step can't be made portable, tell the user.
- **Latest versions** - the latest version is the supported one. `make` installs the build's own tools at pinned, current release series - don't override a `*_VERSION` variable to hold one back. For the package's own dependencies, `python3 -m pip index versions <package>` shows the latest release: move the specifier in `pyproject.toml` to the latest stable release series in the style the package already uses (for example `>= X.Y.0, < X.(Y+1).0`), then `make clean` and `make commit`. Don't raise a floor to a specific patch version unless the package needs that patch. The version specifiers alone decide what is installed - the build adds nothing that changes it, such as a minimum release age: a release series takes each new patch release as it comes out, and a new release series comes only by moving the specifier. Stable means a final release that has had time to settle: how long a new release series takes differs from one dependency to the next, so judge each by its own record - how its recent release series fared, and whether their first releases needed quick fixes - not by a fixed number of days. If a new release series is too new to take, keep the previous one for now and tell the user which dependency waits, and why.
- **Pedantic static analysis** - of all of the project's Python, whatever folder it's in. `make lint` must report nothing. It checks only `src/` by default, so when code is in any other folder, add that folder to `PYLINT_ARGS` in the Makefile, in the same change that adds the code (and to the coverage arguments, as above): `PYLINT_ARGS := $(PYLINT_ARGS) tools/`, after the include. Fix the code; disable a message only for a genuine false positive, on the one line, with the reason. A folder that isn't linted or covered is a gap to fix, even if the package's `CLAUDE.md` or README says that it isn't.
- **No unused code** - delete it, and its tests. pylint reports unused imports, variables, and arguments; it does not report a function, method, or module attribute that nothing references - grep for those.
- **Badge** - a package that meets all of this may carry the badge at the top of its README, with its other badges. Offer it; don't add it to a package that falls short.

  ```markdown
  [![Responsible Maintenance](https://craigahobbs.github.io/responsible-maintenance/badge.svg)](https://craigahobbs.github.io/responsible-maintenance/)
  ```

## Identify

The consumer `Makefile` downloads `Makefile.base` and `pylintrc` (or `Makefile.tool`) on first run, copies from `../python-build` when that tree exists, and `include`s the downloaded file. Those downloads are gitignored; `make clean` deletes them. Do not commit or hand-edit them. Do not rewrite the WGET stub.

Layout for `Makefile.base` packages: `src/<package>/`, tests at `src/tests/`, metadata in `pyproject.toml`. unittest discovery is `-t src/ -s src/tests/`.

**New packages** are created with [the python-build Creator](https://craigahobbs.github.io/python-build/creator/), which generates the Makefile, `pyproject.toml`, README, license, `CLAUDE.md`, a `SPEC.md` to implement, and a copy of this skill at `.claude/skills/python-build/SKILL.md`. Don't hand-assemble a new package when the user can create one there. A created project's Makefile runs a coding agent on `SPEC.md` when the package's first module does not exist, and refuses to from inside an agent session - create that file before running `make`. A package's README says that it is developed using python-build; it does not say how the package was created.

## Commands (`Makefile.base`)

Run from the consumer repo root. `make` creates venvs under `build/venv/` and installs the package editable plus `TESTS_REQUIRE`. Venvs have no pip; extra test packages belong in `TESTS_REQUIRE`, not `pip install`. A venv is not updated once it's created: after changing `TESTS_REQUIRE`, `UNITTEST_PARALLEL`, `SPHINX_DOC`, a `*_VERSION` variable, or the dependencies in `pyproject.toml`, run `make clean` so the next `make` installs the change.

| Target | Purpose |
| --- | --- |
| `make test` | unittest (`-W error`) on each `PYTHON_IMAGES` image |
| `make lint` | pylint on `src` (default image only) |
| `make cover` | branch coverage on the default image; **fails under 100%** unless the Makefile overrides `COVERAGE_REPORT_ARGS`. The report's `Missing` column lists what isn't covered - lines (`12-14`) and branches (`12->15`) |
| `make commit` | `test` + `lint` + `doc` + `cover` — the quality gate |
| `make clean` | `build/`, `dist/`, `.coverage`, egg-info, `__pycache__` (consumer stubs also remove the downloads) |
| `make superclean` | `clean` plus pulled container images |

One test or module (also works with `make cover`):

```
make test TEST=tests.test_module.TestClass.test_name
```

`TEST=` is passed to `python -m unittest`, not to discover. Use the `tests.` prefix. Do not use discover-relative ids such as `test_main.TestMain.test_foo`.

`make -n <target>` prints the commands without running them. `make -j commit` is supported.

Default `make` uses the system Python. Multi-version: `make commit USE_DOCKER=1` or `USE_PODMAN=1`. Cover, lint, doc, and publish run only on the first image in `PYTHON_IMAGES`; remaining images run tests only.

A stale venv fails every target with `build/venv/system/bin/python3: No such file or directory` (`Error 127`): the system Python was upgraded or moved out from under it. The venv's `build/venv/*.build` stamp outlives the interpreter, so `make` never rebuilds it on its own. Run `make clean`, then rerun the target.

HTML coverage: `build/coverage/index.html`. With `UNITTEST_PARALLEL`, the report has no `Missing` column, so look there.

### Only when asked

- `make changelog` — prepends the commits since the last release to `CHANGELOG.md`
- `make gh-pages` — rsync `GHPAGES_SRC` to `../<repo>.gh-pages` (depends on `commit`; does not commit or push the site)
- `make publish` — source distribution (sdist only by default, no wheel) to PyPI via twine (depends on `commit`). **The user runs this.** Don't run it, and don't offer to.

Version for packages is `[project].version` in `pyproject.toml`. Bump it only as part of a release - see [Pre-publish work](#pre-publish-work).

## Local overrides

After this skill, read the consumer `Makefile` and `CLAUDE.md`. Common knobs (full catalog in the README):

- `TESTS_REQUIRE` — extra pip specs for tests
- `COVERAGE_ARGS` — `coverage run` flags (default `--branch`); `--source` adds folders outside `src/`
- `PYLINT_ARGS` — appended pylint flags (often disables missing-docstring), and folders outside `src/`
- `SPHINX_DOC` — unset means `make doc` is a no-op; `make commit` still depends on `doc`
- `UNITTEST_PARALLEL` — use unittest-parallel instead of unittest discover
- `PUBLISH_BUILD_ARGS` — `make publish`'s `python -m build` flags (default `-n --sdist`, source only)
- `PYTHON_IMAGES` / `PYTHON_IMAGES_EXTRA` / `PYTHON_IMAGES_EXCLUDE` — must be set **before** `include Makefile.base`

Do not lower the coverage gate, skip `cover`, or leave untested branches. `# pragma: no cover` only for version/platform-dependent code the consumer already uses that way.

## After a meaningful change: optimize, then simplify

After a meaningful code change - a new feature, a rewrite, a substantial fix - and once `make commit` passes, run the [profile-guided optimization loop](#profile-guided-optimization-loop), then the [simplification loop](#simplification-loop). Then alternate them - optimize, simplify, optimize, simplify - until a full round of each finds nothing worth keeping. Optimization goes first because it adds code and special cases; simplification then tidies what is left without undoing the wins.

- Never mix them. An optimization changes how the code runs and must leave its output identical. A simplification changes how the code reads and must leave its output *and* its timing alone. A behavior change belongs to neither - raise it with the user.
- Each loop's result is its own commit, separate from the feature and from the other loop. Commit only when asked; otherwise leave each result in the working tree and say what is ready.
- Skip both for a trivial change (docs, configuration, a rename, a one-line fix). Skip the optimization loop when the code has no workload worth measuring. Say when you start the loops and when you skip them.
- Don't stop mid-loop to report status. Finish the loop, run the gate, then report once.

Rules for both loops:

- **Scratch files stay out of the commit.** Keep the harness, baseline snapshot, and profiles in `build/pgo/` (gitignored; `make clean` deletes it) and remove anything you put elsewhere before the gate.
- **The gate is `make commit`,** run alone - never while a timing is running, or both are garbage. Read its exit status directly: `make commit | tail` reports `tail`'s status and has hidden a coverage failure before. Run it after every kept change, not only at the end.
- **Time A/B, interleaved.** Machine load drifts a few percent within minutes - enough to fake or hide a win. Alternate baseline and candidate, each in a fresh process, for 3-7 rounds, and compare the **minimum** of each (the median is bimodal on a busy machine). Under about 2% is noise; 3 rounds resolve about ±4%, so a small claimed win needs more rounds. A workload you didn't change, timed in the same runs, is the noise control - if it moves as much as the one you changed, you have measured nothing.
- **Compare output by digest.** The harness prints a hash of everything the workload produced beside its time. An identical digest is the only proof that behavior held.

## Profile-guided optimization loop

Make the code faster without changing what it does. Every kept change is measured, and the output never moves.

Run the harness with the interpreter `make` built - `build/venv/system/bin/python3` on the host (run `make test` once if it isn't there) - and put the source tree under test first on the path with `PYTHONPATH`, which takes precedence over the venv's editable install.

1. **Harness** (`build/pgo/bench.py` - never `profile.py`, `timeit.py`, or any other name that shadows a standard-library module). It runs a realistic workload - real inputs at real sizes, not a synthetic blob - in-process: one warm-up pass, then N timed passes with `time.perf_counter()`. It prints the minimum time and a digest of everything the workload produced (`hashlib.sha256`).
2. **Baseline snapshot.** `mkdir -p build/pgo/base && git archive HEAD src | tar -x -C build/pgo/base`. A copy, not `git stash` - both must exist at once to interleave. In a tree with no commit yet - a new package, or one that isn't a git repository - copy the files instead: `cp -R src build/pgo/base/`. Record the baseline's digest and time.
3. **Profile.** `PYTHONPATH=src build/venv/system/bin/python3 -m cProfile -o build/pgo/prof.out build/pgo/bench.py`, then `build/venv/system/bin/python3 -c "import pstats; pstats.Stats('build/pgo/prof.out').sort_stats('tottime').print_stats(25)"`. `tottime` is self time - where the work is; `cumulative` shows which caller to blame; `print_callers('name')` shows who calls a hot function.
4. **cProfile taxes every function call,** so code made of many small calls looks hotter than it is. The profile says where to look; only the A/B timing, run without the profiler, says what a change is worth. Where the profile is flat, count instead: call counters (how often is this computed - and how often for the same input?), ablation (time the workload with one stage off), and a micro-benchmark of two forms before touching the code.
5. **One candidate, alone.** Take it from the top of the profile, not from reading the code.
6. **Digest first, then tests.** The digest must equal the baseline's. Then `make test`.
7. **A/B** as above: `PYTHONPATH=build/pgo/base/src build/venv/system/bin/python3 build/pgo/bench.py` against `PYTHONPATH=src build/venv/system/bin/python3 build/pgo/bench.py`.
8. **Keep or revert, now.** Keep a repeatable win above the noise. Revert a neutral or negative result immediately - and a small win that costs real code, a public API change, or readability. Write down what you rejected and what it measured.
9. **After a keep:** `make commit` (a fast path is a new branch and needs its own test - or find a branch-free form), re-profile, and continue. Leaving the gate to the end means discovering every uncovered branch and lint message at once.
10. **Stop when the profile is flat** - no hotspot you own above a few percent, or a full round with nothing kept. Then run `make commit` and one last A/B of the working tree against the original baseline.

What usually pays, in order: do the work fewer times (batch calls that are made one item at a time, cache work that is repeated, exit early, remove an accidental quadratic); hoist loop-invariant work out of the loop; replace an interpreted per-element loop with one built-in call (`list.index`, `str.join`, a comprehension, `sum`). CPython has no JIT to speak of, so removing a function call from an inner loop is a real win. What usually doesn't: `is True` / `is False` fast tests, preallocating a list and filling it by index, and micro-reordering of expressions.

Also:

- An in-process win shrinks end to end - for a CLI, interpreter startup and imports dominate. Report the end-to-end number too.
- If a hot path has both a pure-Python and a C implementation, measure both; a change that helps one can hurt the other.
- A real-world workload sometimes exposes a real bug. Fix it separately, with a regression test.
- If a hotspot is real but fixing it means restructuring code that runs rarely, saying so and leaving it alone is a valid result.

**Report:** time before and after for each workload; each kept change with its measured effect; each rejected candidate with its measurement; why the loop stopped and what the profile says is left; the gate's result.

## Simplification loop

The aim is less code, more consistency, and clearer expression - nothing else. Behavior and timing stay where they are.

1. **Baseline.** Start from a clean tree that passes `make commit`, with the optimization loop's result already committed or saved as its own patch. Record the output digest, the timing, and the line count (`wc -l` over the package's modules).
2. **Review whole files, not the diff.** Read every file in scope, start to finish. Two scans find what reading misses: a repeated-window scan (normalize whitespace, hash every four-line window, report the windows that occur more than once) and an unused-declaration scan (count the references to every function, method, class, module attribute, and parameter - `grep -rn` across `src/`; pylint only reports unused imports, variables, and arguments).
3. **Candidates:** dead or unreachable code; unused parameters, fields, variables, and exports; duplicated logic that an *existing* helper already covers; a special case the general path already handles; a guard that restates what its caller or callee guarantees; a construct with a clearly simpler equivalent; a name or control-flow shape that doesn't match its neighbors.
4. **Not candidates:** anything that undoes a deliberate optimization (read the optimization commits first - `git show <commit>`, or the optimization loop's notes if its result isn't committed - and treat that code as off limits unless a timing says otherwise); a new abstraction or file that adds more than it removes; "saves two lines but reads worse"; a rename, reformat, or comment reword for its own sake; any change to a public export, signature, error message, or behavior.
5. **Apply in small batches and gate each one** - `make commit`, and the output digest against the baseline's. A simplification that changes the output is a behavior change in disguise.
6. **Time anything on a hot path, alone, A/B.** A simplification that costs time is an optimization question - leave that code as it was.
7. **Coverage is 100%, so a removed branch takes its test with it,** and unreachable code is deleted, not excluded. Coverage cannot flag a dead `or` operand or a default that is never used, so read for those.
8. **Repeat** until a round's yield is small. Then run `make commit` and a final A/B against the baseline: same digest, timing inside the noise.

If you split the review among parallel reviewers: give each its own scratch copy (shared scratch directories get clobbered), partition by file, name the optimizations that are off limits, and have each return candidates as line range, replacement, why it is equivalent, and lines saved. Apply one reviewer's batch at a time and read every diff against the *current* file - a patch made against the pre-batch file silently reverts the batch before it.

A bug found along the way is not a simplification. Fix it separately, with a regression test that fails without the fix, and report it separately.

**Report:** lines before and after per file; what was removed, merged, or made simpler; what was rejected and why; whether another round is worthwhile.

## Pre-publish work

"Do the pre-publish work" (also "prepare the release", "prepare for publish") means all of the steps below, in order, ending with the package **ready** to publish. **Never run `make publish`, and don't offer to** - publishing is the user's step. Don't stop early: a version bump left uncommitted, or a site left unpushed, is not ready.

1. **Preflight.** `git fetch` and `git status -sb` - a clean tree, on the release branch, level with its remote. Read the last release commit (`git log`, `git show --stat <commit>`) and the top of `CHANGELOG.md` and follow the pattern you find there. If no version was named, bump the patch version and say so. If nothing releasable has changed since the last release, say so instead of releasing.
   List the Python files outside `src/` (`git ls-files '*.py' ':!src/'`), and confirm that the lint and coverage arguments each include every one, or that it's `doc/conf.py`, or that it's generated or copied-in and left out with a comment that says why. Confirm that every folder of Python in `src/` has an `__init__.py`. If one is missing, stop and report it - its lint fixes and its tests, or its move into `src/`, are their own change, before the release.
2. **Dependencies at their latest versions,** as their own commit ahead of the release commit. For each entry in `[project].dependencies` and `TESTS_REQUIRE`, check the latest release (`python3 -m pip index versions <package>`) and move a specifier that is behind to the latest stable release series, in the package's existing style. Then `make clean` and `make commit`, so the gate runs against what users will install. If a dependency was itself just published and pip can't find it yet, the index is cached: `make commit PIP_ARGS='-q --disable-pip-version-check --no-cache-dir'`. Commit with a subject such as `<dependency> X.Y`.
3. **Everything else committed first,** one commit per change - the changelog is generated from commit subjects, so each subject should read as a changelog line.
4. **Bump the version** - `[project].version` in `pyproject.toml`. Grep for the old version elsewhere (README, docs, other manifests) and update what you find.
5. **`make changelog`.** It prepends a `## YYYY-MM-DD` section listing every commit since the last release. Work with the tool - never hand-write a section. If a section is wrong, delete it and run `make changelog` again.
6. **Changelog cleanup** - these edits and no others:
   - rename the new heading to `## X.Y.Z (YYYY-MM-DD)`;
   - delete the previous release commit's own entry (`<package> <previous version>`);
   - delete housekeeping entries that mean nothing to a user of the package (build-system updates, changelog-only commits);
   - keep the tool's format exactly - one blank line between entries, its escaping, its links. Don't reword entries, merge them, or drop a real change.
7. **Release commit** - `CHANGELOG.md` and the version file(s) only, with the subject `<package-name> X.Y.Z`. Then `git push`.
8. **`make clean`, then `make gh-pages`** (when the package publishes a site). The clean matters: a stale `build/` ships pages for things that no longer exist. `make gh-pages` runs `make commit`, then syncs the site into `../<repo>.gh-pages`. It does not commit.
9. **Deploy the site.** In `../<repo>.gh-pages`: review `git status` and the diff (delete strays such as `__pycache__/` or coverage output), then commit everything with the subject `<package-name> X.Y.Z` and `git push`. A Sphinx site embeds the version, so it changes on every release. If the README or other published links point at the site, the site must be live before the package is published.
10. **`git pull`** in the package repository, so its `gh-pages` branch ref is current. Confirm both trees are clean and nothing is unpushed.
11. **Report "ready to publish"** with the version and the two commit ids, and stop. The user runs `make publish` (it builds the source distribution, runs `twine check`, and uploads).

For a **first release or a 1.0**, also: check `pyproject.toml` against a sibling package for missing fields (`description`, `readme`, `license`, `keywords` and `classifiers` that matter, `requires-python`, `[project.urls]`); confirm the name is free on PyPI; and read the README as a stranger would - it is the package's PyPI page.

## Do not

- Add pytest, tox, ruff, black, mypy, or another task runner
- Call pip inside the venv or hard-code `build/venv/.../bin` vs `Scripts`
- Add Sphinx, CI configs, or Makefile-stub rewrites unless asked
- Treat downloaded `Makefile.base` / `pylintrc` / `Makefile.tool` as project source
- Add a dependency without the user's agreement, or hold one at an old version
- Make a recipe run a program the build doesn't install, or work on only one operating system
- Run `make publish`
- Commit benchmark, profile, or baseline scratch files

## `Makefile.tool`

Non-package repos: empty `test` / `lint` / `gh-pages`, `commit` = `test` + `lint`, venv at `build/env` from `TESTS_REQUIRE` (required; run `make clean` after changing it). Extend those targets; use `$(DEFAULT_VENV_BUILD)` as a prerequisite and `$(DEFAULT_VENV_BIN)` / `$(DEFAULT_VENV_PYTHON)` to run tools. No `cover`, `changelog`, or `publish` unless the consumer Makefile adds them.
