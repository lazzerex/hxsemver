package;

import haxe.Timer;
import hxsemver.Version;
import hxsemver.Range;
import hxsemver.Semver;

class Bench {
	static function mustVersion(s:String):Version {
		return switch (Version.parse(s)) {
			case Ok(v): v;
			case Err(_): new Version("0", "0", "0");
		};
	}

	static function mustRange(s:String):Range {
		return switch (Range.parse(s)) {
			case Ok(r): r;
			case Err(_): new Range("", []);
		};
	}

	public static function main() {
		var versions = [
			for (maj in 0...5)
				for (min in 0...10)
					for (pat in 0...10)
						mustVersion('$maj.$min.$pat')
		];
		var shuffled = versions.copy();
		shuffled.reverse();

		var range = mustRange("^2.3.0 || >=4.0.0 <4.8.0");
		var target = mustVersion("2.7.4");

		var t0 = Timer.stamp();
		var hits = 0;
		for (_ in 0...50000) {
			if (range.satisfies(target)) hits++;
		}
		var tSatisfies = Timer.stamp() - t0;

		var t1 = Timer.stamp();
		for (_ in 0...1000) {
			Semver.maxSatisfying(versions, range);
		}
		var tMaxSat = Timer.stamp() - t1;

		var t2 = Timer.stamp();
		for (_ in 0...500) {
			Semver.sort(shuffled);
		}
		var tSort = Timer.stamp() - t2;

		Sys.println('hits=$hits satisfies_50k=${Math.round(tSatisfies * 1000)}ms maxSatisfying_1k=${Math.round(tMaxSat * 1000)}ms sort_500x500=${Math.round(tSort * 1000)}ms');
	}
}
