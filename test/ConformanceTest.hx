package;

import utest.Assert;
import hxsemver.Version;
import hxsemver.Range;
import hxsemver.Semver;

class ConformanceTest extends utest.Test {
	function mustParse(s:String, loose:Bool = false):Version {
		return switch (Version.parse(s, loose)) {
			case Ok(v): v;
			case Err(_):
				Assert.fail("Expected valid version: " + s);
				new Version("0", "0", "0");
		};
	}

	function mustRange(s:String, loose:Bool = false):Range {
		return switch (Range.parse(s, loose)) {
			case Ok(r): r;
			case Err(_):
				Assert.fail("Expected valid range: " + s);
				new Range("", []);
		};
	}

	function testNodeSemverRangesFixtures() {
		var fixtures:Array<{range:String, version:String, expected:Bool, loose:Bool, pre:Bool}> = [
			{range: "1.0.0 - 2.0.0", version: "1.2.3", expected: true, loose: false, pre: false},
			{range: "1.0.0 - 2.0.0", version: "1.0.0", expected: true, loose: false, pre: false},
			{range: "1.0.0 - 2.0.0", version: "2.0.0", expected: true, loose: false, pre: false},
			{range: "1.0.0 - 2.0.0", version: "2.0.1", expected: false, loose: false, pre: false},
			{range: "1.0.0 - 2.0", version: "2.0.9", expected: true, loose: false, pre: false},
			{range: "1.0.0 - 2.0", version: "2.1.0", expected: false, loose: false, pre: false},
			{range: "1.0.0 - 2", version: "2.9.9", expected: true, loose: false, pre: false},
			{range: "1.0.0 - 2", version: "3.0.0", expected: false, loose: false, pre: false},
			{range: "^1.2.3+build", version: "1.2.3", expected: true, loose: false, pre: false},
			{range: "^1.2.3+build", version: "1.3.0", expected: true, loose: false, pre: false},
			{range: "1.2.3-pre+build", version: "1.2.3-pre+other", expected: true, loose: false, pre: false},
			{range: "^0.0.1", version: "0.0.1", expected: true, loose: false, pre: false},
			{range: "^0.0.1", version: "0.0.2", expected: false, loose: false, pre: false},
			{range: "^0.1.0", version: "0.1.5", expected: true, loose: false, pre: false},
			{range: "^0.1.0", version: "0.2.0", expected: false, loose: false, pre: false},
			{range: "~1.2.3-beta.2", version: "1.2.3-beta.4", expected: true, loose: false, pre: false},
			{range: "~1.2.3-beta.2", version: "1.2.4-beta.1", expected: false, loose: false, pre: false},
			{range: ">=1.0.0 <=2.0.0", version: "2.0.0", expected: true, loose: false, pre: false},
			{range: "=1.2.3", version: "1.2.3", expected: true, loose: false, pre: false},
			{range: "1.x || 3.x", version: "3.4.5", expected: true, loose: false, pre: false},
			{range: "1.x || 3.x", version: "2.0.0", expected: false, loose: false, pre: false},
			{range: "~> 1.2.3", version: "1.2.5", expected: true, loose: true, pre: false},
			{range: "~> 1.2.3", version: "1.3.0", expected: false, loose: true, pre: false},
			{range: "=v01.02.03", version: "1.2.3", expected: true, loose: true, pre: false},
			{range: ">1.0.0", version: "2.0.0-alpha.1", expected: true, loose: false, pre: true},
			{range: ">1.0.0", version: "2.0.0-alpha.1", expected: false, loose: false, pre: false}
		];

		for (f in fixtures) {
			Assert.equals(
				f.expected,
				Semver.satisfiesStr(f.version, f.range, f.loose, f.pre),
				'Fixture failed: ${f.version} satisfies ${f.range}'
			);
		}
	}

	function testNodeSemverInvalidVersionsFixtures() {
		var invalids = [
			"1.2.3.4",
			"NOT A VALID VERSION",
			"1.2.3-01",
			"1.2.3-0123",
			"1.2.3-0123.0123",
			"1.1.2+.123",
			"+invalid",
			"-invalid",
			"-invalid+invalid",
			"-invalid.01",
			"alpha",
			"alpha.beta",
			"alpha.beta.1",
			"alpha.1",
			"alpha+beta",
			"alpha_beta",
			"alpha.",
			"alpha..",
			"beta",
			"1.0.0-alpha_beta",
			"-alpha.",
			"1.0.0-alpha..",
			"1.0.0-alpha..1",
			"1.0.0-alpha...1",
			"1.0.0-alpha....1",
			"1.0.0-alpha.....1",
			"1.0.0-alpha......1",
			"1.0.0-alpha.......1",
			"01.1.1",
			"1.01.1",
			"1.1.01",
			"1.2",
			"1.2.3.DEV",
			"1.2-SNAPSHOT",
			"1.2.31.2.3----RC-SNAPSHOT.12.09.1--..12+788",
			"1.2-RC-SNAPSHOT",
			"-1.0.3-gamma+b7718",
			"+justmeta",
			"9.8.7+meta+meta",
			"9.8.7-whatever+meta+meta"
		];

		for (v in invalids) {
			Assert.isFalse(Version.isValid(v, false), 'Expected invalid: $v');
		}
	}

	function testNodeSemverIncrementsFixtures() {
		var cases:Array<{v:String, rel:ReleaseType, id:Null<String>, expected:String}> = [
			{v: "1.2.3", rel: Major, id: null, expected: "2.0.0"},
			{v: "1.2.3", rel: Minor, id: null, expected: "1.3.0"},
			{v: "1.2.3", rel: Patch, id: null, expected: "1.2.4"},
			{v: "1.2.3", rel: Premajor, id: null, expected: "2.0.0-0"},
			{v: "1.2.3", rel: Preminor, id: null, expected: "1.3.0-0"},
			{v: "1.2.3", rel: Prepatch, id: null, expected: "1.2.4-0"},
			{v: "1.2.3", rel: Prerelease, id: null, expected: "1.2.4-0"},
			{v: "1.2.3-0", rel: Major, id: null, expected: "2.0.0"},
			{v: "1.2.3-0", rel: Minor, id: null, expected: "1.3.0"},
			{v: "1.2.3-0", rel: Patch, id: null, expected: "1.2.3"},
			{v: "1.2.0-0", rel: Minor, id: null, expected: "1.2.0"},
			{v: "1.0.0-0", rel: Major, id: null, expected: "1.0.0"},
			{v: "1.2.3-alpha.0.beta", rel: Prerelease, id: null, expected: "1.2.3-alpha.1.beta"},
			{v: "1.2.3-alpha.0.beta", rel: Prerelease, id: "beta", expected: "1.2.3-beta.0"},
			{v: "1.2.3-alpha.0.beta", rel: Prerelease, id: "alpha", expected: "1.2.3-alpha.1.beta"}
		];

		for (c in cases) {
			var parsed = mustParse(c.v);
			switch (Semver.inc(parsed, c.rel, c.id)) {
				case Ok(actual):
					Assert.equals(c.expected, actual.toString(), 'inc(${c.v}, ${c.rel}, ${c.id})');
				case Err(e):
					Assert.fail('Unexpected inc error for ${c.v}: $e');
			}
		}
	}

	function testMinVersionGtrLtrOutsideSimplify() {
		var minCases:Array<{range:String, expected:Null<String>}> = [
			{range: "*", expected: "0.0.0"},
			{range: "^1.2.3", expected: "1.2.3"},
			{range: "~1.2.3", expected: "1.2.3"},
			{range: ">1.2.3", expected: "1.2.4"},
			{range: ">=1.2.3", expected: "1.2.3"},
			{range: "<2.0.0", expected: "0.0.0"},
			{range: ">1.2.3-alpha.1", expected: "1.2.3-alpha.1.0"},
			{range: ">=1.2.3-alpha.1", expected: "1.2.3-alpha.1"},
			{range: ">=0.0.0-alpha", expected: "0.0.0-alpha"},
			{range: "=0.0.0-alpha", expected: "0.0.0-alpha"},
			{range: ">0.0.0-alpha <0.0.0-beta", expected: "0.0.0-alpha.0"},
			{range: "<0.0.0-alpha", expected: "0.0.0-0"},
			{range: "^1.2.3 || ^0.5.0", expected: "0.5.0"},
			{range: ">2.0.0 <1.0.0", expected: null}
		];

		for (mc in minCases) {
			var r = mustRange(mc.range);
			switch (Semver.minVersion(r)) {
				case Some(v):
					Assert.equals(mc.expected, v.toString(), 'minVersion(${mc.range})');
				case None:
					Assert.isNull(mc.expected, 'Expected Some(${mc.expected}) for minVersion(${mc.range})');
			}
		}

		var cachedRange = mustRange("^2.3.4");
		for (_ in 0...2) {
			switch (Semver.minVersion(cachedRange)) {
				case Some(v): Assert.equals("2.3.4", v.toString());
				case None: Assert.fail("Expected Some(2.3.4)");
			}
		}

		var r12 = mustRange("^1.2.0");
		Assert.isTrue(Semver.gtr(mustParse("2.0.0"), r12));
		Assert.isTrue(Semver.gtr(mustParse("2.0.0-alpha.1"), r12, false));
		Assert.isTrue(Semver.gtr(mustParse("2.0.0-alpha.1"), r12, true));
		Assert.isFalse(Semver.gtr(mustParse("1.5.0"), r12));
		Assert.isFalse(Semver.gtr(mustParse("1.1.0"), r12));

		Assert.isTrue(Semver.ltr(mustParse("1.1.9"), r12));
		Assert.isFalse(Semver.ltr(mustParse("1.2.0"), r12));
		Assert.isFalse(Semver.ltr(mustParse("2.0.0"), r12));

		Assert.isTrue(Semver.outside(mustParse("2.0.0"), r12, Hi));
		Assert.isTrue(Semver.outside(mustParse("1.1.9"), r12, Lo));
		Assert.isFalse(Semver.outside(mustParse("1.2.5"), r12, Hi));
		Assert.isFalse(Semver.outside(mustParse("1.2.5"), r12, Lo));

		var versions = [
			mustParse("1.0.0"),
			mustParse("1.0.1"),
			mustParse("1.0.2"),
			mustParse("2.0.0"),
			mustParse("3.0.0")
		];
		var verboseRange = mustRange(">=1.0.0 <=1.0.2 || >=3.0.0 <=3.0.0");
		Assert.equals("1.0.0 - 1.0.2 || 3.0.0", Semver.simplifyRange(versions, verboseRange));
	}

	function testIntersects() {
		Assert.isTrue(Semver.intersects(mustRange("^1.2.0"), mustRange("~1.4.0")));
		Assert.isFalse(Semver.intersects(mustRange("^1.2.0"), mustRange("^2.0.0")));
		Assert.isTrue(Semver.intersects(mustRange(">=1.0.0 <2.0.0"), mustRange("1.5.0 - 3.0.0")));
		Assert.isTrue(Semver.intersects(mustRange(">1.0.0-alpha"), mustRange("<1.0.0-beta")));
		Assert.isTrue(Semver.intersects(mustRange(">1.2.3-1"), mustRange("<1.2.3-3")));
		Assert.isFalse(Semver.intersects(mustRange(">1.0.0-alpha"), mustRange("<1.0.0-alpha.0")));
		Assert.isTrue(Semver.gtr(mustParse("1.0.0"), mustRange(">1.0.0-alpha <1.0.0-beta")));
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
