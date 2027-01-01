package;

import utest.Assert;
import hxsemver.Version;
import hxsemver.Range;
import hxsemver.Semver;
import hxsemver.SemverError;

class IncTest extends utest.Test {
	function mustParse(s:String):Version {
		return switch (Version.parse(s)) {
			case Ok(v): v;
			case Err(e):
				Assert.fail("Failed parse: " + s);
				new Version("0", "0", "0");
		};
	}

	function mustInc(vStr:String, rel:ReleaseType, ?id:String):String {
		var v = mustParse(vStr);
		return switch (Semver.inc(v, rel, id)) {
			case Ok(res): res.toString();
			case Err(e):
				Assert.fail("Failed inc: " + vStr);
				"";
		};
	}

	function testStandardIncrements() {
		Assert.equals("2.0.0", mustInc("1.2.3", Major));
		Assert.equals("1.3.0", mustInc("1.2.3", Minor));
		Assert.equals("1.2.4", mustInc("1.2.3", Patch));

		Assert.equals("1.0.0", mustInc("1.0.0-alpha.1", Major));
		Assert.equals("2.0.0", mustInc("1.2.0-alpha.1", Major));
		Assert.equals("1.2.0", mustInc("1.2.0-alpha.1", Minor));
		Assert.equals("1.3.0", mustInc("1.2.3-alpha.1", Minor));
		Assert.equals("1.2.3", mustInc("1.2.3-alpha.1", Patch));
	}

	function testPrereleaseIncrements() {
		Assert.equals("2.0.0-0", mustInc("1.2.3", Premajor));
		Assert.equals("2.0.0-alpha.0", mustInc("1.2.3", Premajor, "alpha"));
		Assert.equals("1.3.0-beta.0", mustInc("1.2.3", Preminor, "beta"));
		Assert.equals("1.2.4-rc.0", mustInc("1.2.3", Prepatch, "rc"));

		Assert.equals("1.2.4-0", mustInc("1.2.3", Prerelease));
		Assert.equals("1.2.3-alpha.2", mustInc("1.2.3-alpha.1", Prerelease));
		Assert.equals("1.2.3-beta.0", mustInc("1.2.3-alpha.1", Prerelease, "beta"));
		Assert.equals("1.2.3-alpha.2", mustInc("1.2.3-alpha.1", Prerelease, "alpha"));
		Assert.equals("1.2.3-alpha.0", mustInc("1.2.3-alpha", Prerelease));
		Assert.equals("1.2.4-alpha.0", mustInc("1.2.3-beta.1", Prerelease, "alpha"));
		Assert.equals("1.2.4-0.0", mustInc("1.2.3-1", Prerelease, "0"));
		Assert.equals("1.2.4-0.0", mustInc("1.2.3-alpha.1", Prerelease, "0"));
	}

	function testHelpersAndCoerce() {
		var r = switch (Range.parse("^1.2.0")) {
			case Ok(rng): rng;
			case Err(_): new Range("", []);
		};
		var list = [
			mustParse("1.1.0"),
			mustParse("1.2.1"),
			mustParse("1.5.0"),
			mustParse("2.0.0")
		];

		switch (Semver.maxSatisfying(list, r)) {
			case Some(v): Assert.equals("1.5.0", v.toString());
			case None: Assert.fail("Expected maxSatisfying");
		}
		switch (Semver.minSatisfying(list, r)) {
			case Some(v): Assert.equals("1.2.1", v.toString());
			case None: Assert.fail("Expected minSatisfying");
		}

		switch (Semver.coerce("v1.2")) {
			case Some(v): Assert.equals("1.2.0", v.toString());
			case None: Assert.fail("Expected coerce v1.2");
		}
		switch (Semver.coerce("42.6.7.9.3-alpha")) {
			case Some(v): Assert.equals("42.6.7", v.toString());
			case None: Assert.fail("Expected coerce 42.6.7.9.3-alpha");
		}
		switch (Semver.coerce("001.002.003")) {
			case Some(v): Assert.equals("1.2.3", v.toString());
			case None: Assert.fail("Expected coerce 001.002.003");
		}
		switch (Semver.coerce("1.2.3.4", true)) {
			case Some(v): Assert.equals("2.3.4", v.toString());
			case None: Assert.fail("Expected rtl coerce 1.2.3.4");
		}
		switch (Semver.coerce("1.2.3.4.5.6", true)) {
			case Some(v): Assert.equals("4.5.6", v.toString());
			case None: Assert.fail("Expected rtl coerce 1.2.3.4.5.6");
		}
		switch (Semver.coerce("a1.2b3.4.5c", true)) {
			case Some(v): Assert.equals("3.4.5", v.toString());
			case None: Assert.fail("Expected rtl coerce a1.2b3.4.5c");
		}
		switch (Semver.coerce("foo 1.2 bar 3.4", true)) {
			case Some(v): Assert.equals("3.4.0", v.toString());
			case None: Assert.fail("Expected rtl coerce foo 1.2 bar 3.4");
		}
		Assert.same(None, Semver.coerce("no-digits", false));
		Assert.same(None, Semver.coerce("no-digits", true));

		switch (Semver.diff(mustParse("1.2.3"), mustParse("1.3.0"))) {
			case Some(Minor): Assert.isTrue(true);
			case _: Assert.fail("Expected Minor diff");
		}
		Assert.same(Some(Patch), Semver.diff(mustParse("1.2.3-alpha"), mustParse("1.2.3")));
		Assert.same(Some(Minor), Semver.diff(mustParse("1.2.0-alpha"), mustParse("1.2.0")));
		Assert.same(Some(Major), Semver.diff(mustParse("1.0.0-alpha"), mustParse("1.0.0")));
		Assert.same(Some(Prerelease), Semver.diff(mustParse("1.2.3-alpha"), mustParse("1.2.3-beta")));
		Assert.same(Some(Premajor), Semver.diff(mustParse("1.0.0"), mustParse("2.0.0-alpha")));
		Assert.same(Some(Preminor), Semver.diff(mustParse("1.0.0"), mustParse("1.1.0-alpha")));
		Assert.same(Some(Prepatch), Semver.diff(mustParse("1.0.0"), mustParse("1.0.1-alpha")));
		Assert.same(None, Semver.diff(mustParse("1.2.3+a"), mustParse("1.2.3+b")));
	}

	function testFacadeHelpersAndErrorPaths() {
		Assert.same(Some("1.2.3"), Semver.valid("1.2.3"));
		Assert.same(None, Semver.valid("bad"));
		Assert.same(Some(">=1.2.0 <2.0.0-0"), Semver.validRange("^1.2.0"));
		Assert.same(None, Semver.validRange("bad || "));

		var a = mustParse("1.0.0");
		var b = mustParse("2.0.0");
		Assert.equals(1, Semver.rcompare(a, b));
		Assert.isTrue(Semver.eq(a, mustParse("1.0.0+build")));
		Assert.isTrue(Semver.neq(a, b));
		Assert.isTrue(Semver.lt(a, b));
		Assert.isTrue(Semver.lte(a, a));
		Assert.isTrue(Semver.gt(b, a));
		Assert.isTrue(Semver.gte(b, b));

		var desc = Semver.rsort([a, b, mustParse("1.5.0")]);
		Assert.equals("2.0.0", desc[0].toString());
		Assert.equals("1.5.0", desc[1].toString());
		Assert.equals("1.0.0", desc[2].toString());

		var r = switch (Range.parse("^3.0.0")) {
			case Ok(rng): rng;
			case Err(_): new Range("", []);
		};
		Assert.same(None, Semver.maxSatisfying([a, b], r));
		Assert.same(None, Semver.minSatisfying([a, b], r));

		Assert.same(Err(InvalidCharacter(95, 3)), Semver.inc(a, Premajor, "bad_id"));
		Assert.same(Err(LeadingZero("prerelease")), Semver.inc(a, Premajor, "01"));
	}
}
