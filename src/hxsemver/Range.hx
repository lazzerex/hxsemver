package hxsemver;

import hxsemver.Comparator;
import hxsemver.SemverError;

enum RangeNode {
	AnyVersion;
	Primitive(op:ComparatorOp, version:Version);
	Caret(major:String, minor:Option<String>, patch:Option<String>, prerelease:Array<Version.PrereleaseId>);
	Tilde(major:String, minor:Option<String>, patch:Option<String>, prerelease:Array<Version.PrereleaseId>);
	XRange(major:Option<String>, minor:Option<String>, patch:Option<String>);
	Hyphen(from:PartialVersion, to:PartialVersion);
}

class PartialVersion {
	public final major:Option<String>;
	public final minor:Option<String>;
	public final patch:Option<String>;
	public final prerelease:Array<Version.PrereleaseId>;

	public function new(
		major:Option<String>,
		minor:Option<String>,
		patch:Option<String>,
		?prerelease:Array<Version.PrereleaseId>
	) {
		this.major = major;
		this.minor = minor;
		this.patch = patch;
		this.prerelease = prerelease != null ? prerelease : [];
	}

	public function isWildcard():Bool {
		return switch (this.major) {
			case None: true;
			case Some(_): false;
		};
	}
}

class RangeSet {
	public final nodes:Array<RangeNode>;
	public final comparators:Array<Comparator>;

	public function new(nodes:Array<RangeNode>, comparators:Array<Comparator>) {
		this.nodes = nodes;
		this.comparators = comparators;
	}
}

class RangeData {
	public final raw:String;
	public final sets:Array<RangeSet>;
	public var cachedMinVersion:Null<Option<Version>>;

	public function new(raw:String, sets:Array<RangeSet>) {
		this.raw = raw;
		this.sets = sets;
		this.cachedMinVersion = null;
	}
}

@:forward(raw, sets, cachedMinVersion)
abstract Range(RangeData) from RangeData to RangeData {
	public inline function new(raw:String, sets:Array<RangeSet>) {
		this = new RangeData(raw, sets);
	}

	public static inline function parse(input:String, loose:Bool = false):Result<Range, SemverError> {
		return Parser.parseRange(input, loose);
	}

	public static inline function isValid(input:String, loose:Bool = false):Bool {
		return switch (Parser.parseRange(input, loose)) {
			case Ok(_): true;
			case Err(_): false;
		};
	}

	public function satisfies(version:Version, includePrerelease:Bool = false):Bool {
		for (set in this.sets) {
			if (satisfiesSet(version, set.comparators, includePrerelease)) {
				return true;
			}
		}
		return false;
	}

	public static function satisfiesSet(
		version:Version,
		comparators:Array<Comparator>,
		includePrerelease:Bool = false
	):Bool {
		for (comp in comparators) {
			if (!comp.test(version)) {
				return false;
			}
		}

		if (version.prerelease.length > 0 && !includePrerelease) {
			var allowed = false;
			for (comp in comparators) {
				var cv = comp.version;
				if (cv.prerelease.length > 0
					&& cv.major == version.major
					&& cv.minor == version.minor
					&& cv.patch == version.patch) {
					allowed = true;
					break;
				}
			}
			if (!allowed) {
				return false;
			}
		}

		return true;
	}

	public function toString():String {
		var setStrs:Array<String> = [];
		for (set in this.sets) {
			var compStrs:Array<String> = [];
			for (c in set.comparators) {
				compStrs.push(c.toString());
			}
			setStrs.push(compStrs.join(" "));
		}
		return setStrs.join(" || ");
	}
}
