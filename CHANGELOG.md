# Changelog

All notable changes to this project will be documented in this file.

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
