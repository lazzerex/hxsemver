package;

import utest.Assert;
import hxsemver.Version;
import hxsemver.SemverError;

class VersionTest extends utest.Test {
	function unwrapOk(r:Result<Version, SemverError>):Version {
		return switch (r) {
			case Ok(v): v;
			case Err(e):
				Assert.fail("Unexpected error: " + Std.string(e));
				new Version("0", "0", "0");
		};
	}

	function testBasicParsingAndToString() {
		var v = unwrapOk(Version.parse("1.2.3"));
		Assert.equals("1", v.major);
		Assert.equals("2", v.minor);
		Assert.equals("3", v.patch);
		Assert.equals("1.2.3", v.toString());

		var vFull = unwrapOk(Version.parse("1.0.0-alpha.1+20130313144700.exp.sha.5114f85"));
		Assert.equals("1.0.0-alpha.1+20130313144700.exp.sha.5114f85", vFull.toString());
	}

	function testLeadingZeroRejection() {
		Assert.isFalse(Version.isValid("01.2.3"));
		Assert.isFalse(Version.isValid("1.02.3"));
		Assert.isFalse(Version.isValid("1.2.03"));
		Assert.isFalse(Version.isValid("1.2.3-01"));
		Assert.isFalse(Version.isValid("1.2.3-alpha.01"));

		Assert.isTrue(Version.isValid("1.2.3-01a"));
		Assert.isTrue(Version.isValid("1.2.3+01.002"));
		Assert.isTrue(Version.isValid("0.0.0"));
	}

	function testInvalidVersions() {
		var invalids = [
			"",
			"1",
			"1.2",
			"1.2.3.4",
			"v1.2.3",
			" 1.2.3",
			"1.2.3 ",
			"1.2.3-",
			"1.2.3+",
			"1.2.3-alpha.",
			"1.2.3+build.",
			"1.2.3-alpha..1",
			"1.2.3-alpha_1",
			"-1.2.3"
		];
		for (s in invalids) {
			Assert.isFalse(Version.isValid(s), 'Expected "$s" to be invalid');
		}
	}

	function testSpecPrecedenceChain() {

		var chain = [
			"1.0.0-alpha",
			"1.0.0-alpha.1",
			"1.0.0-alpha.beta",
			"1.0.0-beta",
			"1.0.0-beta.2",
			"1.0.0-beta.11",
			"1.0.0-rc.1",
			"1.0.0"
		];
		var parsed = [for (s in chain) unwrapOk(Version.parse(s))];

		for (i in 0...parsed.length) {
			Assert.isTrue(parsed[i] == parsed[i]);
			for (j in (i + 1)...parsed.length) {
				Assert.isTrue(parsed[i] < parsed[j], '${chain[i]} < ${chain[j]}');
				Assert.isTrue(parsed[j] > parsed[i], '${chain[j]} > ${chain[i]}');
				Assert.isTrue(parsed[i] != parsed[j]);
			}
		}
	}

	function testBuildMetadataIgnoredInPrecedence() {
		var a = unwrapOk(Version.parse("1.0.0+build.1"));
		var b = unwrapOk(Version.parse("1.0.0+build.999"));
		var c = unwrapOk(Version.parse("1.0.0"));
		Assert.equals(0, Version.compare(a, b));
		Assert.equals(0, Version.compare(a, c));
		Assert.isTrue(a == b);
		Assert.isTrue(a <= c && a >= c);
	}

	function testBigNumericIdentifiersBeyond32Bit() {

		var big1 = unwrapOk(Version.parse("99999999999999999999999999999.0.0-999999999999999999999998"));
		var big2 = unwrapOk(Version.parse("99999999999999999999999999999.0.0-999999999999999999999999"));
		var hugeMajor = unwrapOk(Version.parse("100000000000000000000000000000.0.0"));

		Assert.isTrue(big1 < big2);
		Assert.isTrue(big2 < hugeMajor);
		Assert.equals("99999999999999999999999999999.0.0-999999999999999999999998", big1.toString());
	}

	function testLooseParsingAndHelpers() {
		var loose = unwrapOk(Version.parse("  =v01.02.03-04.alpha+b1  ", true));
		Assert.equals("1.2.3-4.alpha+b1", loose.toString());
		Assert.equals("1.2.3", loose.formatMain());
		Assert.isTrue(loose.hasPrerelease());

		var stable = unwrapOk(Version.parse("1.2.3"));
		Assert.isFalse(stable.hasPrerelease());
		Assert.equals(-1, loose.compareTo(stable));
		Assert.equals(1, stable.compareTo(loose));
	}

	function testErrorVariants() {
		Assert.same(Err(EmptyInput), Version.parse(""));
		Assert.same(Err(LeadingZero("major")), Version.parse("01.2.3"));
		Assert.same(Err(LeadingZero("minor")), Version.parse("1.02.3"));
		Assert.same(Err(LeadingZero("patch")), Version.parse("1.2.03"));
		Assert.same(Err(LeadingZero("prerelease")), Version.parse("1.2.3-01"));
		Assert.same(Err(EmptyIdentifier("prerelease")), Version.parse("1.2.3-"));
		Assert.same(Err(EmptyIdentifier("build")), Version.parse("1.2.3+"));
		Assert.same(Err(InvalidCharacter(95, 11)), Version.parse("1.2.3-alpha_1"));
		switch (Version.parse("1.2")) {
			case Err(InvalidFormat(_)): Assert.isTrue(true);
			case _: Assert.fail("Expected InvalidFormat");
		}
	}
}
