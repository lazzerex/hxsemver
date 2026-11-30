package;

import utest.Assert;
import hxsemver.Version;
import hxsemver.Range;
import hxsemver.Semver;

class ConformanceTest extends utest.Test {
	function mustParse(s:String):Version {
		return switch (Version.parse(s)) {
			case Ok(v): v;
			case Err(_):
				Assert.fail("Expected valid version: " + s);
				new Version("0", "0", "0");
		};
	}

	function mustRange(s:String):Range {
		return switch (Range.parse(s)) {
			case Ok(r): r;
			case Err(_):
				Assert.fail("Expected valid range: " + s);
				new Range("", []);
		};
	}

	function testNodeSemverFixtures() {
		var fixtures:Array<{range:String, version:String, expected:Bool}> = [
			{range: "1.0.0 - 2.0.0", version: "1.2.3", expected: true},
			{range: "^1.2.3+build", version: "1.2.3", expected: true},
			{range: "^1.2.3+build", version: "1.3.0", expected: true},
			{range: "1.2.3-pre+build", version: "1.2.3-pre+other", expected: true},
			{range: "^0.0.1", version: "0.0.1", expected: true},
			{range: "^0.0.1", version: "0.0.2", expected: false},
			{range: "^0.1.0", version: "0.1.5", expected: true},
			{range: "^0.1.0", version: "0.2.0", expected: false},
			{range: "~1.2.3-beta.2", version: "1.2.3-beta.4", expected: true},
			{range: "~1.2.3-beta.2", version: "1.2.4-beta.1", expected: false},
			{range: ">=1.0.0 <=2.0.0", version: "2.0.0", expected: true},
			{range: "=1.2.3", version: "1.2.3", expected: true},
			{range: "1.x || 3.x", version: "3.4.5", expected: true},
			{range: "1.x || 3.x", version: "2.0.0", expected: false}
		];

		for (f in fixtures) {
			Assert.equals(
				f.expected,
				Semver.satisfiesStr(f.version, f.range),
				'Fixture failed: ${f.version} satisfies ${f.range}'
			);
		}
	}

	function testIntersects() {
		Assert.isTrue(Semver.intersects(mustRange("^1.2.0"), mustRange("~1.4.0")));
		Assert.isFalse(Semver.intersects(mustRange("^1.2.0"), mustRange("^2.0.0")));
		Assert.isTrue(Semver.intersects(mustRange(">=1.0.0 <2.0.0"), mustRange("1.5.0 - 3.0.0")));
	}

	function testPropertyRoundTripAndOrderLaws() {
		var samples = [
			"0.0.0",
			"0.0.1-alpha",
			"0.0.1-alpha.1",
			"0.0.1",
			"0.1.0",
			"1.0.0-0.3.7",
			"1.0.0-x.7.z.92",
			"1.0.0-alpha+001",
			"1.0.0+20130313144700",
			"1.0.0-beta+exp.sha.5114f85",
			"1.2.3",
			"2.0.0",
			"10.20.30"
		];

		var versions:Array<Version> = [];
		for (s in samples) {
			var v = mustParse(s);

			var reparsed = mustParse(v.toString());
			Assert.equals(v.toString(), reparsed.toString());
			Assert.isTrue(v == reparsed);
			versions.push(v);
		}

		for (i in 0...versions.length) {
			for (j in 0...versions.length) {
				var c1 = Version.compare(versions[i], versions[j]);
				var c2 = Version.compare(versions[j], versions[i]);
				Assert.equals(-c1, c2, "Antisymmetry failed");

				for (k in 0...versions.length) {
					var cjk = Version.compare(versions[j], versions[k]);
					var cik = Version.compare(versions[i], versions[k]);
					if (c1 <= 0 && cjk <= 0) {
						Assert.isTrue(cik <= 0, "Transitivity failed");
					}
				}
			}
		}

		var vBuildA = mustParse("1.0.0+first");
		var vBuildB = mustParse("1.0.0+second");
		var vOther = mustParse("0.9.0");
		var sorted = Semver.sort([vBuildA, vOther, vBuildB]);
		Assert.equals("0.9.0", sorted[0].toString());
		Assert.equals("1.0.0+first", sorted[1].toString());
		Assert.equals("1.0.0+second", sorted[2].toString());
	}
}
