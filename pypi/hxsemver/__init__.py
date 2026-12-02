from typing import List, Optional, Dict, Any

try:
    from ._hxsemver import HxSemverPyWrapper as _w
except ImportError as exc:
    raise ImportError(
        "hxsemver compiled module not found. Run `npx haxe pypi/build-pypi.hxml` before building."
    ) from exc


def parse(version: str, loose: bool = False) -> Optional[Dict[str, Any]]:
    res = _w.parse(version, loose)
    if res is None:
        return None
    return {
        "version": res.version,
        "major": res.major,
        "minor": res.minor,
        "patch": res.patch,
        "prerelease": list(res.prerelease),
        "build": list(res.build),
    }


def valid(version: str, loose: bool = False) -> Optional[str]:
    return _w.valid(version, loose)


def compare(a: str, b: str, loose: bool = False) -> int:
    return int(_w.compare(a, b, loose))


def rcompare(a: str, b: str, loose: bool = False) -> int:
    return int(_w.rcompare(a, b, loose))


def eq(a: str, b: str, loose: bool = False) -> bool:
    return bool(_w.eq(a, b, loose))


def neq(a: str, b: str, loose: bool = False) -> bool:
    return bool(_w.neq(a, b, loose))


def lt(a: str, b: str, loose: bool = False) -> bool:
    return bool(_w.lt(a, b, loose))


def lte(a: str, b: str, loose: bool = False) -> bool:
    return bool(_w.lte(a, b, loose))


def gt(a: str, b: str, loose: bool = False) -> bool:
    return bool(_w.gt(a, b, loose))


def gte(a: str, b: str, loose: bool = False) -> bool:
    return bool(_w.gte(a, b, loose))


def satisfies(
    version: str,
    range_expr: str,
    loose: bool = False,
    include_prerelease: bool = False,
) -> bool:
    return bool(_w.satisfies(version, range_expr, loose, include_prerelease))


def valid_range(range_expr: str, loose: bool = False) -> Optional[str]:
    return _w.validRange(range_expr, loose)


def min_version(range_expr: str, loose: bool = False) -> Optional[str]:
    return _w.minVersion(range_expr, loose)


def gtr(
    version: str,
    range_expr: str,
    loose: bool = False,
    include_prerelease: bool = False,
) -> bool:
    return bool(_w.gtr(version, range_expr, loose, include_prerelease))


def ltr(
    version: str,
    range_expr: str,
    loose: bool = False,
    include_prerelease: bool = False,
) -> bool:
    return bool(_w.ltr(version, range_expr, loose, include_prerelease))


def outside(
    version: str,
    range_expr: str,
    hilo: str,
    loose: bool = False,
    include_prerelease: bool = False,
) -> bool:
    return bool(_w.outside(version, range_expr, hilo, loose, include_prerelease))


def simplify_range(
    versions: List[str],
    range_expr: str,
    loose: bool = False,
    include_prerelease: bool = False,
) -> str:
    return str(_w.simplifyRange(list(versions), range_expr, loose, include_prerelease))


def inc(
    version: str,
    release: str,
    identifier: Optional[str] = None,
    loose: bool = False,
) -> Optional[str]:
    return _w.inc(version, release, identifier, loose)


def max_satisfying(
    versions: List[str],
    range_expr: str,
    loose: bool = False,
    include_prerelease: bool = False,
) -> Optional[str]:
    return _w.maxSatisfying(list(versions), range_expr, loose, include_prerelease)


def min_satisfying(
    versions: List[str],
    range_expr: str,
    loose: bool = False,
    include_prerelease: bool = False,
) -> Optional[str]:
    return _w.minSatisfying(list(versions), range_expr, loose, include_prerelease)


def sort(versions: List[str], loose: bool = False) -> List[str]:
    return list(_w.sort(list(versions), loose))


def rsort(versions: List[str], loose: bool = False) -> List[str]:
    return list(_w.rsort(list(versions), loose))


def diff(a: str, b: str, loose: bool = False) -> Optional[str]:
    return _w.diff(a, b, loose)


def coerce(input_str: str, rtl: bool = False) -> Optional[str]:
    return _w.coerce(input_str, rtl)


def intersects(
    r1: str,
    r2: str,
    loose: bool = False,
    include_prerelease: bool = False,
) -> bool:
    return bool(_w.intersects(r1, r2, loose, include_prerelease))


__all__ = [
    "parse",
    "valid",
    "compare",
    "rcompare",
    "eq",
    "neq",
    "lt",
    "lte",
    "gt",
    "gte",
    "satisfies",
    "valid_range",
    "min_version",
    "gtr",
    "ltr",
    "outside",
    "simplify_range",
    "inc",
    "max_satisfying",
    "min_satisfying",
    "sort",
    "rsort",
    "diff",
    "coerce",
    "intersects",
]
