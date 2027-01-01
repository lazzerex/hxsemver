# Contributing to hxsemver

Thank you for contributing to `hxsemver`. Please read the [Code of Conduct](CODE_OF_CONDUCT.md) before participating.

## Development Setup

`hxsemver` pins Haxe `4.3.7` and `utest 1.13.2` through project-local Lix. No global Haxe or Lix installation is required.

```bash
npm ci
npx lix download
```

## Running Tests

Run individual targets or the multi-target runner:

```bash
npx haxe build/test-eval.hxml
npx haxe build/test-js.hxml
npx haxe build/test-python.hxml
npx haxe build/test-neko.hxml

# Run all targets whose runtimes are installed locally:
bash build/test.sh

# Or run a specific subset:
bash build/test.sh eval js python neko
```

Verify wrapper packages when touching public APIs:

```bash
npx haxe npm/build-npm.hxml
npx haxe pypi/build-pypi.hxml
```

## Code Guidelines

- **Zero runtime dependencies:** `src/hxsemver/` must use only the Haxe standard library.
- **Zero regular expressions:** Keep parsing linear and target-independent using ASCII `charCodeAt` / `StringTools.fastCodeAt` scanning.
- **Strict null safety:** All code under `src/hxsemver/` must compile cleanly with `--macro nullSafety("hxsemver", Strict)`.
- **Cross-target parity:** Avoid target-specific `#if` branches in `src/hxsemver/` unless unavoidable, and keep numeric identifiers arbitrary-precision digit strings (do not parse into 32-bit `Int`).
- **Wrapper parity:** Any public API addition or behavior change in `Semver` must be reflected in the npm wrapper (`npm/`), `npm/index.d.ts`, and the PyPI wrapper (`pypi/`).
- **Formatting:** Use tabs in `.hx` files, 2 spaces in `.json`/`.cjs`/`.mjs`/`.ts`/`.yml`, 4 spaces in `.py`, and LF line endings (enforced via `.gitattributes`).

## Pull Requests and Commits

1. Fork the repo and create a branch from `main`.
2. Use Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `build:`, `ci:`, `perf:`, `refactor:`, `chore:`).
3. Keep commits small and focused on one logical change. Do not mix tooling/dependency updates with behavior changes.
4. For bug fixes, add a regression test that fails without the fix and passes with it.
5. Run the test suite across all locally available targets before opening a PR.
