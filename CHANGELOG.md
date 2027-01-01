# Changelog

All notable changes to this project will be documented in this file.

## [0.3.0] - 2027-01-02
### Fixed
- `Semver.minVersion`: Handle `0.0.0-<prerelease>` lower bounds (`>=0.0.0-alpha`, `=0.0.0-alpha`, `>0.0.0-alpha <0.0.0-beta`) instead of clamping to `0.0.0`.
- `Semver.inc`: Increment patch when `Prerelease` switches to a lower-precedence identifier.
- `Semver.intersects` and set satisfiability: Include prerelease successor candidates for strict prerelease intervals (`>1.0.0-alpha <1.0.0-beta`).
- `Semver.outside` / `Semver.gtr`: Align `<X.Y.Z-0` upper-bound prerelease handling with `node-semver` and fix inverted `includePrerelease` behavior.
- `Semver.diff`: Return `Major`, `Minor`, or `Patch` when graduating a prerelease to its matching stable release.
- `Semver.coerce`: Scan right-to-left when `rtl = true` and short-circuit on the first match when `rtl = false`.

### Changed
- Enforced `--macro nullSafety("hxsemver", Strict)` across all build configs and wrappers.
- Encapsulated `RangeData.cachedMinVersion` via `@:allow(hxsemver.Semver)` (removed from public `Range` forwarding).
- Unified JS and Python wrappers into `wrappers/HxSemverWrapper.hx` with zero `Dynamic`, `null` array guards, and native JS `TypeError` / Python `ValueError` exceptions.
- Replaced custom slice-allocating merge sort with Haxe stdlib `haxe.ds.ArraySort.sort`.
- Removed unused `SemverError.InvalidReleaseType` and `PartialVersion.isWildcard()`.

### Added
- Project-local Lix toolchain setup (`package.json`, `package-lock.json`) and pinned CI target libraries (`hxcpp`, `hxjava`, `hxcs`).
- PEP 561 `pypi/hxsemver/py.typed` marker and expanded CI smoke tests (npm ESM, `npm pack`, PyPI wheel venv install).
- `.gitattributes` LF normalization and GitHub community health files (`CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, `SECURITY.md`, `ACCESSIBILITY.md`, issue and PR templates).
- Expanded `utest` coverage to 1,026 assertions (`SemverError` variants, loose versions, `RangeNode` AST, facade helpers, and regression tests).

## [0.2.0] - 2026-12-03
### Added
- `minVersion`, `gtr`, `ltr`, `outside`, and `simplifyRange` helpers across Haxe, npm, and PyPI packages.
- Cached `minVersion` lookup on `Range` instances and static-target microbenchmarks (`test/Bench.hx`, `build/bench.hxml`).
- Expanded `node-semver` conformance fixtures for ranges, invalid versions, increments, and loose operators.

### Fixed
- Normalize whitespace-separated pessimistic (`~>`) operators in loose range parsing.

## [0.1.0] - 2026-11-30
### Added
- Full SemVer 2.0.0 parser, validator, comparator, and formatter (`Version`, `Parser`, `SemverError`).
- Arbitrarily large numeric identifier comparison via ASCII digit-string comparison (immune to 32-bit Int overflow).
- Full npm-style range AST & evaluator (`Range`, `Comparator`): caret (`^`), tilde (`~`), x-ranges (`1.x`, `1.2.*`, `*`), hyphen ranges (`1.2.3 - 2.3.4`), comparators (`<`, `<=`, `>`, `>=`, `=`), whitespace-AND, and `||`-OR.
- npm prerelease matching rule (`satisfies`) and `includePrerelease` option.
- Version helpers (`Semver`): `inc` (major/minor/patch/premajor/preminor/prepatch/prerelease), `maxSatisfying`, `minSatisfying`, `sort`, `rsort`, `diff`, `coerce`, `validRange`, `intersects`.
- Build files for 10 Haxe targets (Eval, JS, Python 3, JVM, C#, C++, HashLink, Lua, PHP, Neko).
- npm (`npm/`) and PyPI (`pypi/`) thin wrapper packages with TypeScript declarations (`index.d.ts`).
