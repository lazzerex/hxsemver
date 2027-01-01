package;

import hxsemver.Version;
import hxsemver.Range;
import hxsemver.Semver;
import hxsemver.SemverError;

typedef ParsedVersionObj = {
	version:String,
	major:String,
	minor:String,
	patch:String,
	prerelease:Array<String>,
	build:Array<String>
};

#if js
@:expose("HxSemver")
#end
@:nullSafety(Strict)
class HxSemverWrapper {
	static function throwInvalid(msg:String):Void {
		#if js
		js.Syntax.code("throw new TypeError({0})", msg);
		#elseif python
		python.Syntax.code("raise ValueError({0})", msg);
		#else
		throw new haxe.Exception(msg);
		#end
	}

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

	public static function parse(version:String, loose:Bool = false):Null<ParsedVersionObj> {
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
								case Numeric(d): d;
								case Alphanumeric(s): s;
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
			case _:
				throwInvalid("Invalid SemVer version in compare");
				0;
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
		versions:Null<Array<String>>,
		range:String,
		loose:Bool = false,
		includePrerelease:Bool = false
	):String {
		if (versions == null) return range;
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
		versions:Null<Array<String>>,
		range:String,
		loose:Bool = false,
		includePrerelease:Bool = false
	):Null<String> {
		if (versions == null) return null;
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
		versions:Null<Array<String>>,
		range:String,
		loose:Bool = false,
		includePrerelease:Bool = false
	):Null<String> {
		if (versions == null) return null;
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

	public static function sort(versions:Null<Array<String>>, loose:Bool = false):Array<String> {
		if (versions == null) return [];
		var parsed:Array<Version> = [];
		for (s in versions) {
			switch (Version.parse(s, loose)) {
				case Ok(v): parsed.push(v);
				case Err(_):
					throwInvalid("Invalid SemVer version in sort: " + s);
					return [];
			}
		}
		return [for (v in Semver.sort(parsed)) v.toString()];
	}

	public static function rsort(versions:Null<Array<String>>, loose:Bool = false):Array<String> {
		if (versions == null) return [];
		var parsed:Array<Version> = [];
		for (s in versions) {
			switch (Version.parse(s, loose)) {
				case Ok(v): parsed.push(v);
				case Err(_):
					throwInvalid("Invalid SemVer version in rsort: " + s);
					return [];
			}
		}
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
