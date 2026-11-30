package hxsemver;

import hxsemver.SemverError;

enum PrereleaseId {
	Numeric(digits:String);
	Alphanumeric(text:String);
}

class VersionData {
	public final major:String;
	public final minor:String;
	public final patch:String;
	public final prerelease:Array<PrereleaseId>;
	public final build:Array<String>;

	public function new(
		major:String,
		minor:String,
		patch:String,
		?prerelease:Array<PrereleaseId>,
		?build:Array<String>
	) {
		this.major = major;
		this.minor = minor;
		this.patch = patch;
		this.prerelease = prerelease != null ? prerelease : [];
		this.build = build != null ? build : [];
	}
}

@:forward(major, minor, patch, prerelease, build)
abstract Version(VersionData) from VersionData to VersionData {
	public inline function new(
		major:String,
		minor:String,
		patch:String,
		?prerelease:Array<PrereleaseId>,
		?build:Array<String>
	) {
		this = new VersionData(major, minor, patch, prerelease, build);
	}

	public static inline function parse(input:String, loose:Bool = false):Result<Version, SemverError> {
		return Parser.parseVersion(input, loose);
	}

	public static inline function isValid(input:String, loose:Bool = false):Bool {
		return switch (Parser.parseVersion(input, loose)) {
			case Ok(_): true;
			case Err(_): false;
		};
	}

	public static function compareDigits(a:String, b:String):Int {
		if (a.length != b.length) {
			return a.length < b.length ? -1 : 1;
		}
		for (i in 0...a.length) {
			var ca = a.charCodeAt(i);
			var cb = b.charCodeAt(i);
			if (ca != cb) {
				var va = ca != null ? ca : 0;
				var vb = cb != null ? cb : 0;
				return va < vb ? -1 : 1;
			}
		}
		return 0;
	}

	public static function compareAscii(a:String, b:String):Int {
		var len = a.length < b.length ? a.length : b.length;
		for (i in 0...len) {
			var ca = a.charCodeAt(i);
			var cb = b.charCodeAt(i);
			if (ca != cb) {
				var va = ca != null ? ca : 0;
				var vb = cb != null ? cb : 0;
				return va < vb ? -1 : 1;
			}
		}
		if (a.length == b.length) {
			return 0;
		}
		return a.length < b.length ? -1 : 1;
	}

	public static function comparePrereleaseId(a:PrereleaseId, b:PrereleaseId):Int {
		return switch ([a, b]) {
			case [Numeric(da), Numeric(db)]:
				compareDigits(da, db);
			case [Numeric(_), Alphanumeric(_)]:
				-1;
			case [Alphanumeric(_), Numeric(_)]:
				1;
			case [Alphanumeric(sa), Alphanumeric(sb)]:
				compareAscii(sa, sb);
		};
	}

	public static function compare(a:Version, b:Version):Int {
		var cMajor = compareDigits(a.major, b.major);
		if (cMajor != 0) return cMajor;

		var cMinor = compareDigits(a.minor, b.minor);
		if (cMinor != 0) return cMinor;

		var cPatch = compareDigits(a.patch, b.patch);
		if (cPatch != 0) return cPatch;

		var preA = a.prerelease;
		var preB = b.prerelease;

		if (preA.length == 0 && preB.length == 0) return 0;
		if (preA.length == 0) return 1;
		if (preB.length == 0) return -1;

		var minLen = preA.length < preB.length ? preA.length : preB.length;
		for (i in 0...minLen) {
			var cmp = comparePrereleaseId(preA[i], preB[i]);
			if (cmp != 0) return cmp;
		}

		if (preA.length == preB.length) return 0;
		return preA.length < preB.length ? -1 : 1;
	}

	public inline function compareTo(other:Version):Int {
		return compare(this, other);
	}

	@:op(A == B)
	public static inline function eq(a:Version, b:Version):Bool {
		return compare(a, b) == 0;
	}

	@:op(A != B)
	public static inline function neq(a:Version, b:Version):Bool {
		return compare(a, b) != 0;
	}

	@:op(A < B)
	public static inline function lt(a:Version, b:Version):Bool {
		return compare(a, b) < 0;
	}

	@:op(A <= B)
	public static inline function lte(a:Version, b:Version):Bool {
		return compare(a, b) <= 0;
	}

	@:op(A > B)
	public static inline function gt(a:Version, b:Version):Bool {
		return compare(a, b) > 0;
	}

	@:op(A >= B)
	public static inline function gte(a:Version, b:Version):Bool {
		return compare(a, b) >= 0;
	}

	public function toString():String {
		var buf = new StringBuf();
		buf.add(this.major);
		buf.add(".");
		buf.add(this.minor);
		buf.add(".");
		buf.add(this.patch);

		if (this.prerelease.length > 0) {
			buf.add("-");
			for (i in 0...this.prerelease.length) {
				if (i > 0) buf.add(".");
				switch (this.prerelease[i]) {
					case Numeric(d): buf.add(d);
					case Alphanumeric(s): buf.add(s);
				}
			}
		}

		if (this.build.length > 0) {
			buf.add("+");
			for (i in 0...this.build.length) {
				if (i > 0) buf.add(".");
				buf.add(this.build[i]);
			}
		}

		return buf.toString();
	}

	public function formatMain():String {
		return this.major + "." + this.minor + "." + this.patch;
	}

	public function hasPrerelease():Bool {
		return this.prerelease.length > 0;
	}
}
