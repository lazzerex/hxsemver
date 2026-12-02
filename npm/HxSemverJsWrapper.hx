package;

import hxsemver.Version;
import hxsemver.Range;
import hxsemver.Semver;
import hxsemver.SemverError;

@:expose("HxSemver")
class HxSemverJsWrapper {
	static function releaseFromString(s:String):Null<ReleaseType> {
		return switch (s) {
			case "major": Major;
			case "minor": Minor;
			case "patch": Patch;
			case "premajor": Premajor;
			case "preminor": Preminor;
			case "prepatch": Prepatch;
			case "prerelease": Prerelease;
			case _: null;
		};
	}

	static function releaseToString(r:ReleaseType):String {
		return switch (r) {
			case Major: "major";
			case Minor: "minor";
			case Patch: "patch";
			case Premajor: "premajor";
			case Preminor: "preminor";
			case Prepatch: "prepatch";
			case Prerelease: "prerelease";
		};
	}

	public static function parse(version:String, loose:Bool = false):Null<Dynamic> {
		return switch (Version.parse(version, loose)) {
			case Ok(v):
				{
					version: v.toString(),
					major: v.major,
					minor: v.minor,
					patch: v.patch,
					prerelease: [
						for (p in v.prerelease)
							switch (p) {
								case Numeric(d): (d : Dynamic);
								case Alphanumeric(s): (s : Dynamic);
							}
					],
					build: v.build
				};
			case Err(_): null;
		};
	}

	public static function valid(version:String, loose:Bool = false):Null<String> {
		return switch (Semver.valid(version, loose)) {
			case Some(s): s;
			case None: null;
		};
	}

	public static function compare(a:String, b:String, loose:Bool = false):Int {
		return switch ([Version.parse(a, loose), Version.parse(b, loose)]) {
			case [Ok(va), Ok(vb)]: Version.compare(va, vb);
			case _: throw "Invalid SemVer version in compare";
		};
	}

	public static function rcompare(a:String, b:String, loose:Bool = false):Int {
		return compare(b, a, loose);
	}

	public static function eq(a:String, b:String, loose:Bool = false):Bool {
		return compare(a, b, loose) == 0;
	}

	public static function neq(a:String, b:String, loose:Bool = false):Bool {
		return compare(a, b, loose) != 0;
	}

	public static function lt(a:String, b:String, loose:Bool = false):Bool {
		return compare(a, b, loose) < 0;
	}

	public static function lte(a:String, b:String, loose:Bool = false):Bool {
		return compare(a, b, loose) <= 0;
	}

	public static function gt(a:String, b:String, loose:Bool = false):Bool {
		return compare(a, b, loose) > 0;
	}

	public static function gte(a:String, b:String, loose:Bool = false):Bool {
		return compare(a, b, loose) >= 0;
	}

	public static function satisfies(
		version:String,
		range:String,
		loose:Bool = false,
		includePrerelease:Bool = false
	):Bool {
		return Semver.satisfiesStr(version, range, loose, includePrerelease);
	}

	public static function validRange(range:String, loose:Bool = false):Null<String> {
		return switch (Semver.validRange(range, loose)) {
			case Some(s): s;
			case None: null;
		};
	}

	public static function minVersion(range:String, loose:Bool = false):Null<String> {
		return switch (Range.parse(range, loose)) {
			case Ok(r):
				switch (Semver.minVersion(r)) {
					case Some(v): v.toString();
					case None: null;
				};
			case Err(_): null;
		};
	}

	public static function gtr(
		version:String,
		range:String,
		loose:Bool = false,
		includePrerelease:Bool = false
	):Bool {
		return switch ([Version.parse(version, loose), Range.parse(range, loose)]) {
			case [Ok(v), Ok(r)]: Semver.gtr(v, r, includePrerelease);
			case _: false;
		};
	}

	public static function ltr(
		version:String,
		range:String,
		loose:Bool = false,
		includePrerelease:Bool = false
	):Bool {
		return switch ([Version.parse(version, loose), Range.parse(range, loose)]) {
			case [Ok(v), Ok(r)]: Semver.ltr(v, r, includePrerelease);
			case _: false;
		};
	}

	public static function outside(
		version:String,
		range:String,
		hilo:String,
		loose:Bool = false,
		includePrerelease:Bool = false
	):Bool {
		var bound = switch (hilo) {
			case ">": Hi;
			case "<": Lo;
			case _: return false;
		};
		return switch ([Version.parse(version, loose), Range.parse(range, loose)]) {
			case [Ok(v), Ok(r)]: Semver.outside(v, r, bound, includePrerelease);
			case _: false;
		};
	}

	public static function simplifyRange(
		versions:Array<String>,
		range:String,
		loose:Bool = false,
		includePrerelease:Bool = false
	):String {
		var r = switch (Range.parse(range, loose)) {
			case Ok(rng): rng;
			case Err(_): return range;
		};
		var parsed:Array<Version> = [];
		for (s in versions) {
			switch (Version.parse(s, loose)) {
				case Ok(v): parsed.push(v);
				case Err(_):
			}
		}
		return Semver.simplifyRange(parsed, r, includePrerelease);
	}

	public static function inc(
		version:String,
		release:String,
		?identifier:String,
		loose:Bool = false
	):Null<String> {
		var rel = releaseFromString(release);
		if (rel == null) return null;
		return switch (Version.parse(version, loose)) {
			case Ok(v):
				switch (Semver.inc(v, rel, identifier)) {
					case Ok(next): next.toString();
					case Err(_): null;
				};
			case Err(_): null;
		};
	}

	public static function maxSatisfying(
		versions:Array<String>,
		range:String,
		loose:Bool = false,
		includePrerelease:Bool = false
	):Null<String> {
		var r = switch (Range.parse(range, loose)) {
			case Ok(rng): rng;
			case Err(_): return null;
		};
		var parsed:Array<Version> = [];
		for (s in versions) {
			switch (Version.parse(s, loose)) {
				case Ok(v): parsed.push(v);
				case Err(_):
			}
		}
		return switch (Semver.maxSatisfying(parsed, r, includePrerelease)) {
			case Some(v): v.toString();
			case None: null;
		};
	}

	public static function minSatisfying(
		versions:Array<String>,
		range:String,
		loose:Bool = false,
		includePrerelease:Bool = false
	):Null<String> {
		var r = switch (Range.parse(range, loose)) {
			case Ok(rng): rng;
			case Err(_): return null;
		};
		var parsed:Array<Version> = [];
		for (s in versions) {
			switch (Version.parse(s, loose)) {
				case Ok(v): parsed.push(v);
				case Err(_):
			}
		}
		return switch (Semver.minSatisfying(parsed, r, includePrerelease)) {
			case Some(v): v.toString();
			case None: null;
		};
	}

	public static function sort(versions:Array<String>, loose:Bool = false):Array<String> {
		var parsed = [
			for (s in versions)
				switch (Version.parse(s, loose)) {
					case Ok(v): v;
					case Err(_): throw "Invalid SemVer version in sort: " + s;
				}
		];
		return [for (v in Semver.sort(parsed)) v.toString()];
	}

	public static function rsort(versions:Array<String>, loose:Bool = false):Array<String> {
		var parsed = [
			for (s in versions)
				switch (Version.parse(s, loose)) {
					case Ok(v): v;
					case Err(_): throw "Invalid SemVer version in rsort: " + s;
				}
		];
		return [for (v in Semver.rsort(parsed)) v.toString()];
	}

	public static function diff(a:String, b:String, loose:Bool = false):Null<String> {
		return switch ([Version.parse(a, loose), Version.parse(b, loose)]) {
			case [Ok(va), Ok(vb)]:
				switch (Semver.diff(va, vb)) {
					case Some(rt): releaseToString(rt);
					case None: null;
				};
			case _: null;
		};
	}

	public static function coerce(input:String, rtl:Bool = false):Null<String> {
		return switch (Semver.coerce(input, rtl)) {
			case Some(v): v.toString();
			case None: null;
		};
	}

	public static function intersects(
		r1:String,
		r2:String,
		loose:Bool = false,
		includePrerelease:Bool = false
	):Bool {
		return switch ([Range.parse(r1, loose), Range.parse(r2, loose)]) {
			case [Ok(rng1), Ok(rng2)]: Semver.intersects(rng1, rng2, includePrerelease);
			case _: false;
		};
	}
}
