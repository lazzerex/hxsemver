# Security Policy

## Supported Versions

| Version | Supported |
|---|---|
| `0.2.x` | Yes |
| `< 0.2.0` | No |

## Reporting a Vulnerability

Please **do not** open a public GitHub issue for security vulnerabilities.

Report vulnerabilities privately through GitHub Security Advisories on this repository:

- https://github.com/lazzerex/hxsemver/security/advisories/new

Include in your report:

- Affected package (`haxelib`, `npm`, or `pypi`) and version
- Target runtime and Haxe version (if applicable)
- Minimal reproduction input or code snippet
- Expected vs actual impact (for example: crash, CPU exhaustion, bypass of version range checks)

## Response Process

- We aim to acknowledge reports within 7 days.
- Once confirmed, we will develop a fix and regression test privately, then publish a patched release and advisory.

## Security Design Notes

- `hxsemver` uses a hand-written linear ASCII scanner with zero regular expressions to avoid backtracking ReDoS vulnerabilities.
- Core parsing and comparison perform no network I/O, filesystem access, or dynamic code evaluation.
- When accepting untrusted version or range strings from external callers, consider bounding input length at your application boundary before calling range intersection helpers (`intersects`).
