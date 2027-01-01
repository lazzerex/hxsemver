package;

import utest.Assert;
import hxsemver.Version;
import hxsemver.Range;
import hxsemver.Semver;

class RangeTest extends utest.Test {
	function sat(vStr:String, rStr:String, includePre:Bool = false):Bool {
		return Semver.satisfiesStr(vStr, rStr, false, includePre);
	}

	function testEmptyAndWildcard() {
		Assert.isTrue(sat("1.2.3", ""));
		Assert.isTrue(sat("0.0.0", "*"));
		Assert.isTrue(sat("5.4.3", "x"));
		Assert.isTrue(sat("5.4.3", "X"));
		Assert.isFalse(sat("1.2.3-alpha.1", "*"));
		Assert.isTrue(sat("1.2.3-alpha.1", "*", true));
	}

	function testCaretRanges() {

		Assert.isTrue(sat("1.2.3", "^1.2.3"));
		Assert.isTrue(sat("1.9.9", "^1.2.3"));
		Assert.isFalse(sat("1.2.2", "^1.2.3"));
		Assert.isFalse(sat("2.0.0", "^1.2.3"));
		Assert.isFalse(sat("2.0.0-alpha.1", "^1.2.3"));

		Assert.isTrue(sat("0.2.3", "^0.2.3"));
		Assert.isTrue(sat("0.2.9", "^0.2.3"));
		Assert.isFalse(sat("0.3.0", "^0.2.3"));
		Assert.isFalse(sat("0.2.2", "^0.2.3"));

		Assert.isTrue(sat("0.0.3", "^0.0.3"));
		Assert.isFalse(sat("0.0.4", "^0.0.3"));
		Assert.isFalse(sat("0.0.2", "^0.0.3"));

		Assert.isTrue(sat("0.5.0", "^0.x"));
		Assert.isFalse(sat("1.0.0", "^0.x"));
		Assert.isTrue(sat("0.0.9", "^0.0.x"));
		Assert.isFalse(sat("0.1.0", "^0.0.x"));
	}

	function testTildeRanges() {

		Assert.isTrue(sat("1.2.3", "~1.2.3"));
		Assert.isTrue(sat("1.2.9", "~1.2.3"));
		Assert.isFalse(sat("1.3.0", "~1.2.3"));
		Assert.isFalse(sat("1.2.2", "~1.2.3"));

		Assert.isTrue(sat("1.2.0", "~1.2"));
		Assert.isFalse(sat("1.3.0", "~1.2"));

		Assert.isTrue(sat("1.9.0", "~1"));
		Assert.isFalse(sat("2.0.0", "~1"));
	}

	function testXRangesAndHyphenRanges() {
		Assert.isTrue(sat("1.0.0", "1.x"));
		Assert.isTrue(sat("1.9.9", "1.x"));
		Assert.isFalse(sat("2.0.0", "1.x"));

		Assert.isTrue(sat("1.2.0", "1.2.*"));
		Assert.isTrue(sat("1.2.99", "1.2.*"));
		Assert.isFalse(sat("1.3.0", "1.2.*"));

		Assert.isTrue(sat("1.2.3", "1.2.3 - 2.3.4"));
		Assert.isTrue(sat("2.0.0", "1.2.3 - 2.3.4"));
		Assert.isTrue(sat("2.3.4", "1.2.3 - 2.3.4"));
		Assert.isFalse(sat("2.3.5", "1.2.3 - 2.3.4"));

		Assert.isTrue(sat("2.3.9", "1.2.3 - 2.3"));
		Assert.isFalse(sat("2.4.0", "1.2.3 - 2.3"));
	}

	function testLogicalAndOrAndNpmPrereleaseRule() {
		Assert.isTrue(sat("1.4.0", ">=1.2.7 <1.3.0 || >=1.4.0 <1.5.0"));
		Assert.isFalse(sat("1.3.5", ">=1.2.7 <1.3.0 || >=1.4.0 <1.5.0"));

		Assert.isTrue(sat("1.2.3-alpha.7", ">1.2.3-alpha.3"));
		Assert.isFalse(sat("3.4.5-alpha.9", ">1.2.3-alpha.3"));
		Assert.isTrue(sat("3.4.5-alpha.9", ">1.2.3-alpha.3", true));
	}

	function testValidationFormattingAndAst() {
		Assert.isTrue(Range.isValid("^1.2.3"));
		Assert.isFalse(Range.isValid("1.2.3 || "));
		Assert.isFalse(Range.isValid("invalid-range"));

		switch (Range.parse("^1.2.3 || ~2.0 || 3.x || 4.0.0 - 5.0.0 || *")) {
			case Ok(r):
				Assert.equals(5, r.sets.length);
				Assert.equals(">=1.2.3 <2.0.0-0 || >=2.0.0 <2.1.0-0 || >=3.0.0 <4.0.0-0 || >=4.0.0 <=5.0.0 || >=0.0.0", r.toString());
				switch (r.sets[0].nodes[0]) {
					case Caret("1", Some("2"), Some("3"), _): Assert.isTrue(true);
					case _: Assert.fail("Expected Caret node");
				}
				switch (r.sets[1].nodes[0]) {
					case Tilde("2", Some("0"), None, _): Assert.isTrue(true);
					case _: Assert.fail("Expected Tilde node");
				}
				switch (r.sets[2].nodes[0]) {
					case XRange(Some("3"), None, None): Assert.isTrue(true);
					case _: Assert.fail("Expected XRange node");
				}
				switch (r.sets[3].nodes[0]) {
					case Hyphen(_, _): Assert.isTrue(true);
					case _: Assert.fail("Expected Hyphen node");
				}
				switch (r.sets[4].nodes[0]) {
					case AnyVersion: Assert.isTrue(true);
					case _: Assert.fail("Expected AnyVersion node");
				}
			case Err(e):
				Assert.fail("Unexpected range error: " + Std.string(e));
		}
	}
}
