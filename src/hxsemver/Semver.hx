package hxsemver;

import hxsemver.Comparator;
import hxsemver.Range;
import hxsemver.SemverError;
import hxsemver.Version;

enum ReleaseType {
	Major;
	Minor;
	Patch;
	Premajor;
	Preminor;
	Prepatch;
	Prerelease;
}

enum OutsideBound {
	Hi;
	Lo;
}

class Semver {
	public static inline function parse(input:String, loose:Bool = false):Result<Version, SemverError> {
		return Version.parse(input, loose);
	}

	public static inline function valid(input:String, loose:Bool = false):Option<String> {
		return switch (Version.parse(input, loose)) {
			case Ok(v): Some(v.toString());
			case Err(_): None;
		};
	}

	public static inline function isValid(input:String, loose:Bool = false):Bool {
		return Version.isValid(input, loose);
	}

	public static inline function compare(a:Version, b:Version):Int {
		return Version.compare(a, b);
	}

	public static inline function rcompare(a:Version, b:Version):Int {
		return Version.compare(b, a);
	}

	public static inline function eq(a:Version, b:Version):Bool {
		return Version.compare(a, b) == 0;
	}

	public static inline function neq(a:Version, b:Version):Bool {
		return Version.compare(a, b) != 0;
	}

	public static inline function lt(a:Version, b:Version):Bool {
		return Version.compare(a, b) < 0;
	}

	public static inline function lte(a:Version, b:Version):Bool {
		return Version.compare(a, b) <= 0;
	}

	public static inline function gt(a:Version, b:Version):Bool {
		return Version.compare(a, b) > 0;
	}

	public static inline function gte(a:Version, b:Version):Bool {
		return Version.compare(a, b) >= 0;
	}

	public static inline function parseRange(input:String, loose:Bool = false):Result<Range, SemverError> {
		return Range.parse(input, loose);
	}

	public static function validRange(input:String, loose:Bool = false):Option<String> {
		return switch (Range.parse(input, loose)) {
			case Ok(r): Some(r.toString());
			case Err(_): None;
		};
	}

	public static function satisfies(
		version:Version,
		range:Range,
		includePrerelease:Bool = false
	):Bool {
		return range.satisfies(version, includePrerelease);
	}

	public static function satisfiesStr(
		versionStr:String,
		rangeStr:String,
		loose:Bool = false,
		includePrerelease:Bool = false
	):Bool {
		return switch ([Version.parse(versionStr, loose), Range.parse(rangeStr, loose)]) {
			case [Ok(v), Ok(r)]: r.satisfies(v, includePrerelease);
			case _: false;
		};
	}

	public static function inc(
		v:Version,
		release:ReleaseType,
		?identifier:String
	):Result<Version, SemverError> {
		var hasId = identifier != null && identifier.length > 0;
		var baseId:Null<PrereleaseId> = null;

		if (hasId) {
			var idStr = identifier != null ? identifier : "";
			for (i in 0...idStr.length) {
				var c = idStr.charCodeAt(i);
				var code = c != null ? c : -1;
				var validChar = (code >= 48 && code <= 57)
					|| (code >= 65 && code <= 90)
					|| (code >= 97 && code <= 122)
					|| code == 45;
				if (!validChar) {
					return Err(InvalidCharacter(code, i));
				}
			}
			var allDigits = true;
			for (i in 0...idStr.length) {
				var c = idStr.charCodeAt(i);
				var code = c != null ? c : -1;
				if (code < 48 || code > 57) {
					allDigits = false;
					break;
				}
			}
			if (allDigits) {
				if (idStr.length > 1 && idStr.charCodeAt(0) == 48) {
					return Err(LeadingZero("prerelease"));
				}
				baseId = Numeric(idStr);
			} else {
				baseId = Alphanumeric(idStr);
			}
		}

		return switch (release) {
			case Premajor:
				var pre:Array<PrereleaseId> = baseId != null ? [baseId, Numeric("0")] : [Numeric("0")];
				Ok(new Version(Parser.incDigits(v.major), "0", "0", pre, []));

			case Preminor:
				var pre:Array<PrereleaseId> = baseId != null ? [baseId, Numeric("0")] : [Numeric("0")];
				Ok(new Version(v.major, Parser.incDigits(v.minor), "0", pre, []));

			case Prepatch:
				var pre:Array<PrereleaseId> = baseId != null ? [baseId, Numeric("0")] : [Numeric("0")];
				Ok(new Version(v.major, v.minor, Parser.incDigits(v.patch), pre, []));

			case Major:
				if (v.minor == "0" && v.patch == "0" && v.prerelease.length > 0) {
					Ok(new Version(v.major, "0", "0", [], []));
				} else {
					Ok(new Version(Parser.incDigits(v.major), "0", "0", [], []));
				}

			case Minor:
				if (v.patch == "0" && v.prerelease.length > 0) {
					Ok(new Version(v.major, v.minor, "0", [], []));
				} else {
					Ok(new Version(v.major, Parser.incDigits(v.minor), "0", [], []));
				}

			case Patch:
				if (v.prerelease.length > 0) {
					Ok(new Version(v.major, v.minor, v.patch, [], []));
				} else {
					Ok(new Version(v.major, v.minor, Parser.incDigits(v.patch), [], []));
				}

			case Prerelease:
				if (v.prerelease.length == 0) {
					var pre:Array<PrereleaseId> = baseId != null ? [baseId, Numeric("0")] : [Numeric("0")];
					Ok(new Version(v.major, v.minor, Parser.incDigits(v.patch), pre, []));
				} else {
					var nextPre = bumpPrereleaseArray(v.prerelease, baseId);
					var cand = new Version(v.major, v.minor, v.patch, nextPre, []);
					if (Version.compare(cand, v) <= 0) {
						Ok(new Version(v.major, v.minor, Parser.incDigits(v.patch), nextPre, []));
					} else {
						Ok(cand);
					}
				}
		};
	}

	static function bumpPrereleaseArray(
		current:Array<PrereleaseId>,
		baseId:Null<PrereleaseId>
	):Array<PrereleaseId> {
		if (baseId != null) {
			var matchesPrefix = current.length > 0 && switch ([current[0], baseId]) {
				case [Alphanumeric(a), Alphanumeric(b)]: a == b;
				case [Numeric(a), Numeric(b)]: a == b;
				case _: false;
			};
			if (!matchesPrefix) {
				return [baseId, Numeric("0")];
			}
		}

		var copy = current.copy();
		var lastNumericIdx = -1;
		var i = copy.length - 1;
		while (i >= 0) {
			switch (copy[i]) {
				case Numeric(_):
					lastNumericIdx = i;
					break;
				case Alphanumeric(_):
			}
			i--;
		}

		if (lastNumericIdx >= 0) {
			switch (copy[lastNumericIdx]) {
				case Numeric(d):
					copy[lastNumericIdx] = Numeric(Parser.incDigits(d));
				case Alphanumeric(_):
			}
			return copy;
		} else {
			copy.push(Numeric("0"));
			return copy;
		}
	}

	public static function maxSatisfying(
		versions:Array<Version>,
		range:Range,
		includePrerelease:Bool = false
	):Option<Version> {
		var best:Null<Version> = null;
		for (v in versions) {
			if (range.satisfies(v, includePrerelease)) {
				if (best == null || Version.compare(v, best) > 0) {
					best = v;
				}
			}
		}
		return best != null ? Some(best) : None;
	}

	public static function minSatisfying(
		versions:Array<Version>,
		range:Range,
		includePrerelease:Bool = false
	):Option<Version> {
		var best:Null<Version> = null;
		for (v in versions) {
			if (range.satisfies(v, includePrerelease)) {
				if (best == null || Version.compare(v, best) < 0) {
					best = v;
				}
			}
		}
		return best != null ? Some(best) : None;
	}

	public static function minVersion(range:Range):Option<Version> {
		var cached = range.cachedMinVersion;
		if (cached != null) {
			return cached;
		}

		var best:Null<Version> = null;
		for (set in range.sets) {
			var setMin:Null<Version> = null;
			for (comp in set.comparators) {
				var cv = comp.version;
				var cand:Null<Version> = switch (comp.op) {
					case Eq | Gte:
						new Version(cv.major, cv.minor, cv.patch, cv.prerelease);
					case Gt:
						if (cv.prerelease.length > 0) {
							var nextPre = cv.prerelease.copy();
							nextPre.push(Numeric("0"));
							new Version(cv.major, cv.minor, cv.patch, nextPre);
						} else {
							new Version(cv.major, cv.minor, Parser.incDigits(cv.patch));
						}
					case Lt | Lte:
						null;
				};
				if (cand != null && (setMin == null || Version.compare(cand, setMin) > 0)) {
					setMin = cand;
				}
			}

			if (setMin == null) {
				setMin = new Version("0", "0", "0");
			}

			if (setMin != null) {
				if (!Range.satisfiesSet(setMin, set.comparators, false)) {
					var withPre = new Version(setMin.major, setMin.minor, setMin.patch, [Numeric("0")]);
					if (Range.satisfiesSet(withPre, set.comparators, false)) {
						setMin = withPre;
					} else {
						setMin = null;
					}
				}
			}

			if (setMin != null && (best == null || Version.compare(setMin, best) < 0)) {
				best = setMin;
			}
		}

		var res = best != null ? Some(best) : None;
		range.cachedMinVersion = res;
		return res;
	}

	public static function gtr(
		version:Version,
		range:Range,
		includePrerelease:Bool = false
	):Bool {
		return outside(version, range, Hi, includePrerelease);
	}

	public static function ltr(
		version:Version,
		range:Range,
		includePrerelease:Bool = false
	):Bool {
		return outside(version, range, Lo, includePrerelease);
	}

	public static function outside(
		version:Version,
		range:Range,
		hilo:OutsideBound,
		includePrerelease:Bool = false
	):Bool {
		if (range.satisfies(version, includePrerelease)) {
			return false;
		}

		var hasSatisfiableSet = false;
		for (set in range.sets) {
			if (!isSetSatisfiable(set.comparators, includePrerelease)) {
				continue;
			}
			hasSatisfiableSet = true;
			switch (hilo) {
				case Hi:
					var high = highComparator(set.comparators);
					if (high == null) {
						return false;
					}
					var cmp = Version.compare(version, high.version);
					if (cmp < 0) {
						return false;
					}
					if (cmp == 0 && high.op == Lte) {
						return false;
					}
					if (high.op == Lt
						&& high.version.prerelease.length == 1
						&& (switch (high.version.prerelease[0]) {
							case Numeric("0"): true;
							case _: false;
						})
						&& version.major == high.version.major
						&& version.minor == high.version.minor
						&& version.patch == high.version.patch
						&& version.prerelease.length > 0
						&& !includePrerelease) {
						return false;
					}

				case Lo:
					var low = lowComparator(set.comparators);
					if (low == null) {
						return false;
					}
					var cmp = Version.compare(version, low.version);
					if (cmp > 0) {
						return false;
					}
					if (cmp == 0 && (low.op == Gte || low.op == Eq)) {
						return false;
					}
			}
		}

		return hasSatisfiableSet;
	}

	static function highComparator(comparators:Array<Comparator>):Null<Comparator> {
		var best:Null<Comparator> = null;
		for (c in comparators) {
			switch (c.op) {
				case Eq | Lt | Lte:
					if (best == null) {
						best = c;
					} else {
						var cmp = Version.compare(c.version, best.version);
						if (cmp < 0 || (cmp == 0 && c.op == Lt && best.op == Lte)) {
							best = c;
						}
					}
				case Gt | Gte:
			}
		}
		return best;
	}

	static function lowComparator(comparators:Array<Comparator>):Null<Comparator> {
		var best:Null<Comparator> = null;
		for (c in comparators) {
			switch (c.op) {
				case Eq | Gt | Gte:
					if (best == null) {
						best = c;
					} else {
						var cmp = Version.compare(c.version, best.version);
						if (cmp > 0 || (cmp == 0 && c.op == Gt && best.op == Gte)) {
							best = c;
						}
					}
				case Lt | Lte:
			}
		}
		return best;
	}

	static function appendBoundaryCandidates(candidates:Array<Version>, comparators:Array<Comparator>):Void {
		for (comp in comparators) {
			var v = comp.version;
			candidates.push(v);
			candidates.push(new Version(v.major, v.minor, v.patch));
			candidates.push(new Version(v.major, v.minor, Parser.incDigits(v.patch)));
			candidates.push(new Version(v.major, Parser.incDigits(v.minor), "0"));
			candidates.push(new Version(Parser.incDigits(v.major), "0", "0"));
			candidates.push(new Version(v.major, v.minor, v.patch, [Numeric("0")]));
			if (v.prerelease.length > 0) {
				var nextPre = v.prerelease.copy();
				nextPre.push(Numeric("0"));
				candidates.push(new Version(v.major, v.minor, v.patch, nextPre));
			}
		}
	}

	static function isSetSatisfiable(comparators:Array<Comparator>, includePrerelease:Bool):Bool {
		var candidates:Array<Version> = [
			new Version("0", "0", "0"),
			new Version("0", "0", "0", [Numeric("0")])
		];
		appendBoundaryCandidates(candidates, comparators);
		for (cand in candidates) {
			if (Range.satisfiesSet(cand, comparators, includePrerelease)) {
				return true;
			}
		}
		return false;
	}

	public static function simplifyRange(
		versions:Array<Version>,
		range:Range,
		includePrerelease:Bool = false
	):String {
		var sorted = sort(versions);
		var ranges:Array<String> = [];
		var first:Null<Version> = null;
		var prev:Null<Version> = null;

		for (v in sorted) {
			if (range.satisfies(v, includePrerelease)) {
				if (first == null) {
					first = v;
				}
				prev = v;
			} else if (first != null && prev != null) {
				ranges.push(formatSpan(first, prev));
				first = null;
				prev = null;
			}
		}

		if (first != null && prev != null) {
			ranges.push(formatSpan(first, prev));
		}

		if (ranges.length == 0) {
			return range.raw;
		}

		var simplified = ranges.join(" || ");
		return simplified.length < range.raw.length ? simplified : range.raw;
	}

	static function formatSpan(first:Version, last:Version):String {
		return Version.compare(first, last) == 0
			? first.toString()
			: first.toString() + " - " + last.toString();
	}

	public static function sort(versions:Array<Version>):Array<Version> {
		return stableMergeSort(versions, false);
	}

	public static function rsort(versions:Array<Version>):Array<Version> {
		return stableMergeSort(versions, true);
	}

	static function stableMergeSort(arr:Array<Version>, descending:Bool):Array<Version> {
		if (arr.length <= 1) {
			return arr.copy();
		}
		var mid = arr.length >> 1;
		var left = stableMergeSort(arr.slice(0, mid), descending);
		var right = stableMergeSort(arr.slice(mid), descending);
		return mergeSorted(left, right, descending);
	}

	static function mergeSorted(left:Array<Version>, right:Array<Version>, descending:Bool):Array<Version> {
		var result:Array<Version> = [];
		var i = 0;
		var j = 0;
		while (i < left.length && j < right.length) {
			var cmp = Version.compare(left[i], right[j]);
			var takeLeft = descending ? (cmp >= 0) : (cmp <= 0);
			if (takeLeft) {
				result.push(left[i]);
				i++;
			} else {
				result.push(right[j]);
				j++;
			}
		}
		while (i < left.length) {
			result.push(left[i]);
			i++;
		}
		while (j < right.length) {
			result.push(right[j]);
			j++;
		}
		return result;
	}

	public static function diff(a:Version, b:Version):Option<ReleaseType> {
		if (Version.compare(a, b) == 0) {
			return None;
		}

		var hasPre = a.prerelease.length > 0 || b.prerelease.length > 0;
		var high = Version.compare(a, b) > 0 ? a : b;

		if (a.major != b.major) {
			if (hasPre && high.minor == "0" && high.patch == "0" && high.prerelease.length > 0) {
				return Some(Premajor);
			}
			return Some(Major);
		}
		if (a.minor != b.minor) {
			if (hasPre && high.patch == "0" && high.prerelease.length > 0) {
				return Some(Preminor);
			}
			return Some(Minor);
		}
		if (a.patch != b.patch) {
			if (hasPre && high.prerelease.length > 0) {
				return Some(Prepatch);
			}
			return Some(Patch);
		}
		return Some(Prerelease);
	}

	public static function coerce(input:String, rtl:Bool = false):Option<Version> {
		if (input == null || input.length == 0) {
			return None;
		}

		var matches:Array<{major:String, minor:String, patch:String}> = [];
		var i = 0;
		while (i < input.length) {
			var c = input.charCodeAt(i);
			var code = c != null ? c : -1;
			if (code >= 48 && code <= 57) {
				var start = i;
				while (i < input.length) {
					var dc = input.charCodeAt(i);
					var dcode = dc != null ? dc : -1;
					if (dcode >= 48 && dcode <= 57) i++; else break;
				}
				var maj = stripZeros(input.substr(start, i - start));
				var min = "0";
				var pat = "0";

				if (i < input.length && input.charCodeAt(i) == 46) {
					var afterDot1 = i + 1;
					if (afterDot1 < input.length) {
						var mc = input.charCodeAt(afterDot1);
						var mcode = mc != null ? mc : -1;
						if (mcode >= 48 && mcode <= 57) {
							i = afterDot1;
							var mStart = i;
							while (i < input.length) {
								var dc = input.charCodeAt(i);
								var dcode = dc != null ? dc : -1;
								if (dcode >= 48 && dcode <= 57) i++; else break;
							}
							min = stripZeros(input.substr(mStart, i - mStart));

							if (i < input.length && input.charCodeAt(i) == 46) {
								var afterDot2 = i + 1;
								if (afterDot2 < input.length) {
									var pc = input.charCodeAt(afterDot2);
									var pcode = pc != null ? pc : -1;
									if (pcode >= 48 && pcode <= 57) {
										i = afterDot2;
										var pStart = i;
										while (i < input.length) {
											var dc = input.charCodeAt(i);
											var dcode = dc != null ? dc : -1;
											if (dcode >= 48 && dcode <= 57) i++; else break;
										}
										pat = stripZeros(input.substr(pStart, i - pStart));
									}
								}
							}
						}
					}
				}
				matches.push({major: maj, minor: min, patch: pat});
			} else {
				i++;
			}
		}

		if (matches.length == 0) {
			return None;
		}
		var chosen = rtl ? matches[matches.length - 1] : matches[0];
		return Some(new Version(chosen.major, chosen.minor, chosen.patch));
	}

	static function stripZeros(s:String):String {
		var i = 0;
		while (i < s.length - 1 && s.charCodeAt(i) == 48) {
			i++;
		}
		return s.substr(i);
	}

	public static function intersects(r1:Range, r2:Range, includePrerelease:Bool = false):Bool {
		for (set1 in r1.sets) {
			for (set2 in r2.sets) {
				if (setsIntersect(set1.comparators, set2.comparators, includePrerelease)) {
					return true;
				}
			}
		}
		return false;
	}

	static function setsIntersect(
		c1:Array<Comparator>,
		c2:Array<Comparator>,
		includePrerelease:Bool
	):Bool {
		var candidates:Array<Version> = [
			new Version("0", "0", "0"),
			new Version("0", "0", "0", [Numeric("0")])
		];
		appendBoundaryCandidates(candidates, c1);
		appendBoundaryCandidates(candidates, c2);

		for (cand in candidates) {
			if (Range.satisfiesSet(cand, c1, includePrerelease)
				&& Range.satisfiesSet(cand, c2, includePrerelease)) {
				return true;
			}
		}
		return false;
	}
}
