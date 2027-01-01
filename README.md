<h1 align="center">
	<img width="300" alt="hxsemver-logo" src="https://github.com/user-attachments/assets/94fe5013-e0d1-4b60-bea5-3eee53cd18a3" />
</h1>

<p align="center">
  <strong>A spec-compliant SemVer 2.0.0 and npm-style range library in pure cross-platform Haxe.</strong><br />
  One Haxe codebase with zero regular expressions, arbitrary-precision numeric identifiers,
  and strict compile-time null safety. Compiles cleanly across 10 Haxe targets and ships
  native packages for Haxelib, npm (ESM, CommonJS, and TypeScript), and PyPI.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Haxe-4.3.7-EA8220?logo=haxe&logoColor=white" alt="Haxe 4.3.7" />
  <img src="https://img.shields.io/badge/SemVer-2.0.0-2EA44F" alt="SemVer 2.0.0" />
  <img src="https://img.shields.io/badge/Null_Safety-Strict-4B9CD3" alt="Strict Null Safety" />
  <img src="https://img.shields.io/badge/Targets-10_Platforms-333333" alt="10 Platforms" />
  <img src="https://img.shields.io/badge/npm-ESM_%2B_CJS_%2B_TS-CB3837?logo=npm&logoColor=white" alt="npm" />
  <img src="https://img.shields.io/badge/PyPI-Python_3.8%2B-3776AB?logo=pypi&logoColor=white" alt="PyPI" />
</p>

<p align="center">
  <a href="https://github.com/lazzerex/hxsemver/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/lazzerex/hxsemver/ci.yml?label=CI&logo=githubactions&logoColor=white" alt="CI status" /></a>
  <img src="https://img.shields.io/badge/license-MIT-green" alt="MIT license" />
  <img src="https://img.shields.io/badge/status-0.2.0-blue" alt="Version 0.2.0" />
</p>

<p align="center">
  <a href="#why-hxsemver">Why hxsemver</a> ·
  <a href="#core-capabilities">Core capabilities</a> ·
  <a href="#target-support-matrix">Target matrix</a> ·
  <a href="#getting-started">Getting started</a> ·
  <a href="#api-reference">API reference</a> ·
  <a href="#project-layout">Project layout</a> ·
  <a href="#differences-from-node-semver">Differences from node-semver</a>
</p>

---

## Why hxsemver

Semantic versioning libraries often break subtly across runtimes: regular expression
engines differ in backtracking behavior, 32-bit integers overflow on large build or
prerelease numbers, and dynamic null semantics leak onto static targets.

`hxsemver` solves this with a single pure-Haxe implementation built around a hand-written
ASCII `charCodeAt` scanner, arbitrary-length digit-string comparison, and typed
`Result` / `Option` return values verified under `--macro nullSafety("hxsemver")`.
The same core compiles to 10 Haxe targets and powers thin, idiomatic wrappers for
JavaScript/TypeScript and Python.

## Core capabilities

**SemVer 2.0.0 parsing and ordering**

- Full compliance with the SemVer 2.0.0 specification, including prerelease precedence chains
  and build metadata exclusion from equality and ordering.
- Digit-string storage for numeric identifiers, comparing by length and lexicographical order
  to avoid 32-bit or 64-bit integer overflow.
- Operator overloads (`==`, `!=`, `<`, `<=`, `>`, `>=`) on the `Version` abstract.

**npm-style range AST and evaluation**

- Parses caret (`^`), tilde (`~`), x-ranges (`1.x`, `1.2.*`, `*`), hyphen ranges (`1.2.3 - 2.3.4`),
  primitive comparators (`<`, `<=`, `>`, `>=`, `=`), whitespace-AND, and `||`-OR into an enum AST.
- Implements npm's prerelease tuple matching rule alongside an opt-in `includePrerelease` flag.
- Correctly handles `^0.x` and `^0.0.x` zero-major constraints.

**Version manipulation and utilities**

- `inc` supporting `Major`, `Minor`, `Patch`, `Premajor`, `Preminor`, `Prepatch`, and `Prerelease`.
- `maxSatisfying`, `minSatisfying`, `minVersion`, `gtr`, `ltr`, `outside`, `simplifyRange`, `validRange`, and `intersects`.
- Stable merge sort (`sort` and `rsort`), `diff`, and `coerce` (`"v1.2"` to `1.2.0`).

**Multi-ecosystem packaging**

- Haxelib package with scoped Lix configuration (`4.3.7`).
- npm package exposing camelCase functions, CommonJS and ESM entry points, and `index.d.ts`.
- PyPI package exposing snake_case functions with type annotations.

## Target support matrix

| Target | Build file | Status | Haxe version | Runtime |
|---|---|---|---|---|
| **Eval (`--interp`)** | `build/test-eval.hxml` | Verified | 4.3.7 | Haxe Eval |
| **JavaScript (Node)** | `build/test-js.hxml` | Verified | 4.3.7 | Node.js |
| **Python 3** | `build/test-python.hxml` | Verified | 4.3.7 | Python 3.8+ |
| **JVM** | `build/test-jvm.hxml` | Verified | 4.3.7 | Java 17+ (`hxjava`) |
| **C#** | `build/test-cs.hxml` | Verified (Haxe 4.3 only; dropped in Haxe 5) | 4.3.7 | Mono / .NET (`hxcs`) |
| **C++** | `build/test-cpp.hxml` | Verified | 4.3.7 | `hxcpp` + g++/clang |
| **HashLink** | `build/test-hl.hxml` | Verified | 4.3.7 | HashLink (`hl`) |
| **Lua** | `build/test-lua.hxml` | Verified | 4.3.7 | Lua 5.3+ |
| **PHP** | `build/test-php.hxml` | Verified | 4.3.7 | PHP 8.1+ CLI |
| **Neko** | `build/test-neko.hxml` | Verified | 4.3.7 | NekoVM (`neko`) |

Run `bash build/test.sh` locally to execute the shared `utest` suite against every installed toolchain, or `npx haxe build/bench.hxml` to benchmark C++, HashLink, and JVM.

## Getting started

### Prerequisites

- Node.js 18+ (pins [Lix](https://github.com/lix-pm/lix.client) locally in `package.json`; no global install required)
- Optional target runtimes: Python 3.8+, JDK 17+, Mono/.NET (Haxe 4.3 only), g++/clang, HashLink, Lua 5.3+ (with `lrexlib-pcre2`, `luautf8`, `luv`), PHP 8.1+, NekoVM

### Install and run tests

```bash
npm ci
npx lix download

npx haxe build/test-eval.hxml
npx haxe build/test-js.hxml
npx haxe build/test-python.hxml
npx haxe build/test-neko.hxml

bash build/test.sh
```

### Usage examples

**Haxe**

```haxe
import hxsemver.Version;
import hxsemver.Range;
import hxsemver.Semver;

class Example {
	static function main() {
		switch ([Version.parse("1.2.3-alpha.1"), Range.parse("^1.2.0")]) {
			case [Ok(v), Ok(r)]:
				trace(v.toString());
				trace(r.satisfies(v));
				trace(r.satisfies(v, true));
				trace(Semver.minVersion(r));
			case _:
		}

		switch ([Version.parse("1.0.0-alpha"), Version.parse("1.0.0-alpha.1")]) {
			case [Ok(a), Ok(b)]:
				trace(a < b);
			case _:
		}
	}
}
```

**JavaScript / TypeScript**

```ts
import { parse, satisfies, inc, maxSatisfying, minVersion, gtr, coerce } from 'hxsemver';

const v = parse('1.2.3-beta.1');
console.log(satisfies('1.4.2', '^1.2.0'));
console.log(inc('1.2.3', 'minor'));
console.log(maxSatisfying(['1.0.0', '1.4.2', '2.0.0'], '^1.0.0'));
console.log(minVersion('^1.2.0'));
console.log(gtr('2.0.0', '^1.2.0'));
console.log(coerce('v1.2'));
```

**Python**

```python
import hxsemver

v = hxsemver.parse("1.2.3-beta.1")
assert hxsemver.satisfies("1.4.2", "^1.2.0") is True
assert hxsemver.inc("1.2.3", "minor") == "1.3.0"
assert hxsemver.max_satisfying(["1.0.0", "1.4.2", "2.0.0"], "^1.0.0") == "1.4.2"
assert hxsemver.min_version("^1.2.0") == "1.2.0"
assert hxsemver.gtr("2.0.0", "^1.2.0") is True
assert hxsemver.coerce("v1.2") == "1.2.0"
```

## API reference

| Function | Haxe signature | Description |
|---|---|---|
| `Version.parse` | `(input:String, loose:Bool = false):Result<Version, SemverError>` | Parses a SemVer 2.0.0 string into a typed `Result` |
| `Version.isValid` | `(input:String, loose:Bool = false):Bool` | Checks whether a version string is valid |
| `Version.compare` | `(a:Version, b:Version):Int` | Compares precedence (`-1`, `0`, `1`), ignoring build metadata |
| `Range.parse` | `(input:String, loose:Bool = false):Result<Range, SemverError>` | Parses an npm-style range expression into an AST |
| `Range.satisfies` | `(version:Version, includePrerelease:Bool = false):Bool` | Tests whether a version satisfies the range |
| `Semver.inc` | `(v:Version, release:ReleaseType, ?identifier:String):Result<Version, SemverError>` | Increments a version by release level |
| `Semver.maxSatisfying` | `(versions:Array<Version>, range:Range, includePrerelease:Bool = false):Option<Version>` | Returns the highest version matching a range |
| `Semver.minSatisfying` | `(versions:Array<Version>, range:Range, includePrerelease:Bool = false):Option<Version>` | Returns the lowest version matching a range |
| `Semver.minVersion` | `(range:Range):Option<Version>` | Returns the lowest possible version that can satisfy a range |
| `Semver.gtr` | `(version:Version, range:Range, includePrerelease:Bool = false):Bool` | Checks if a version is greater than all versions matching a range |
| `Semver.ltr` | `(version:Version, range:Range, includePrerelease:Bool = false):Bool` | Checks if a version is less than all versions matching a range |
| `Semver.outside` | `(version:Version, range:Range, hilo:OutsideBound, includePrerelease:Bool = false):Bool` | Checks if a version falls outside a range on the `Hi` (`>`) or `Lo` (`<`) side |
| `Semver.simplifyRange` | `(versions:Array<Version>, range:Range, includePrerelease:Bool = false):String` | Simplifies a range to a minimal subset covering matching versions |
| `Semver.sort` / `rsort` | `(versions:Array<Version>):Array<Version>` | Stable ascending or descending merge sort |
| `Semver.diff` | `(a:Version, b:Version):Option<ReleaseType>` | Returns the highest-precedence difference |
| `Semver.coerce` | `(input:String, rtl:Bool = false):Option<Version>` | Coerces partial version strings into `major.minor.patch` |
| `Semver.validRange` | `(input:String, loose:Bool = false):Option<String>` | Validates and normalizes a range expression |
| `Semver.intersects` | `(r1:Range, r2:Range, includePrerelease:Bool = false):Bool` | Checks if two ranges share any matching version |

## Project layout

```text
hxsemver/
├── .haxerc                  # Pinned Haxe 4.3.7 version for Lix
├── build.hxml               # Root build config for Haxe Language Server (Zed / VS Code)
├── haxelib.json             # Haxelib package metadata
├── README.md
├── CHANGELOG.md
├── LICENSE
├── .github/workflows/ci.yml # Multi-target test matrix workflow
├── haxe_libraries/          # Scoped Lix dependency definitions
├── src/hxsemver/
│   ├── SemverError.hx       # SemverError, Result<T, E>, and Option<T> enums
│   ├── Version.hx           # Version abstract, ASCII digit comparison, operators
│   ├── Comparator.hx        # Primitive comparator operators and evaluation
│   ├── Range.hx             # Range AST nodes, RangeSet, and prerelease matching
│   ├── Parser.hx            # Zero-regex charCodeAt version and range parser
│   └── Semver.hx            # Public facade, inc, range helpers, sort, coerce, diff, intersects
├── test/
│   ├── Main.hx              # utest runner entry point
│   ├── VersionTest.hx       # Spec precedence, leading-zero, and big-number tests
│   ├── RangeTest.hx         # Caret, tilde, x-range, hyphen, and prerelease rule tests
│   ├── IncTest.hx           # Increment, coerce, diff, and satisfying helper tests
│   ├── ConformanceTest.hx   # node-semver fixtures and order/round-trip properties
│   └── Bench.hx             # Microbenchmark for satisfies, maxSatisfying, and sort
├── build/                   # Per-target .hxml configs (eval, js, python, jvm, cs, cpp, hl, lua, php, neko)
├── npm/                     # JS/TS wrapper, CommonJS + ESM entry points, index.d.ts
└── pypi/                    # Python wrapper, snake_case API, pyproject.toml
```

## Differences from node-semver

- **Arbitrary-precision numeric identifiers:** `node-semver` caps numeric identifiers at `Number.MAX_SAFE_INTEGER` (`9007199254740991`). `hxsemver` stores numeric parts as validated ASCII digit strings and compares them by length and lexicographical order across all targets.
- **Typed `Result` and `Option` returns:** Core Haxe functions return `Result<T, SemverError>` and `Option<T>` rather than `null` or untyped exceptions.
- **Strict parsing by default:** `loose` defaults to `false` across all APIs, rejecting leading `v`/`=`, surrounding whitespace, and leading zeros in numeric identifiers unless explicitly enabled.

## License

MIT. See [LICENSE](LICENSE).
