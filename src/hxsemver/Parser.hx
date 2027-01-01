package hxsemver;

import hxsemver.Comparator;
import hxsemver.Range;
import hxsemver.SemverError;
import hxsemver.Version;

class Parser {
	static inline var CODE_TAB = 9;
	static inline var CODE_LF = 10;
	static inline var CODE_CR = 13;
	static inline var CODE_SPACE = 32;
	static inline var CODE_STAR = 42;
	static inline var CODE_PLUS = 43;
	static inline var CODE_HYPHEN = 45;
	static inline var CODE_DOT = 46;
	static inline var CODE_0 = 48;
	static inline var CODE_9 = 57;
	static inline var CODE_LT = 60;
	static inline var CODE_EQ = 61;
	static inline var CODE_GT = 62;
	static inline var CODE_A = 65;
	static inline var CODE_V_UPPER = 86;
	static inline var CODE_X_UPPER = 88;
	static inline var CODE_Z = 90;
	static inline var CODE_CARET = 94;
	static inline var CODE_a = 97;
	static inline var CODE_v = 118;
	static inline var CODE_x = 120;
	static inline var CODE_z = 122;
	static inline var CODE_PIPE = 124;
	static inline var CODE_TILDE = 126;

	static inline function isSpace(c:Int):Bool {
		return c == CODE_SPACE || c == CODE_TAB || c == CODE_LF || c == CODE_CR;
	}

	static inline function isDigit(c:Int):Bool {
		return c >= CODE_0 && c <= CODE_9;
	}

	static inline function isAlpha(c:Int):Bool {
		return (c >= CODE_A && c <= CODE_Z) || (c >= CODE_a && c <= CODE_z);
	}

	static inline function isIdentChar(c:Int):Bool {
		return isDigit(c) || isAlpha(c) || c == CODE_HYPHEN;
	}

	static inline function isXChar(c:Int):Bool {
		return c == CODE_x || c == CODE_X_UPPER || c == CODE_STAR;
	}

	static inline function codeAt(s:String, idx:Int):Int {
		var c = s.charCodeAt(idx);
		return c != null ? c : -1;
	}

	static function trimAscii(s:String):String {
		var start = 0;
		var end = s.length;
		while (start < end && isSpace(codeAt(s, start))) {
			start++;
		}
		while (end > start && isSpace(codeAt(s, end - 1))) {
			end--;
		}
		return s.substr(start, end - start);
	}

	static function isAllDigits(s:String):Bool {
		if (s.length == 0) return false;
		for (i in 0...s.length) {
			if (!isDigit(codeAt(s, i))) return false;
		}
		return true;
	}

	public static function stripLeadingZeros(s:String):String {
		var i = 0;
		while (i < s.length - 1 && codeAt(s, i) == CODE_0) {
			i++;
		}
		return s.substr(i);
	}

	public static function parseVersion(input:String, loose:Bool = false):Result<Version, SemverError> {
		if (input == null) {
			return Err(EmptyInput);
		}
		var s = loose ? trimAscii(input) : input;
		if (s.length == 0) {
			return Err(EmptyInput);
		}

		var pos = 0;
		if (loose) {
			while (pos < s.length) {
				var c = codeAt(s, pos);
				if (c == CODE_v || c == CODE_V_UPPER || c == CODE_EQ || isSpace(c)) {
					pos++;
				} else {
					break;
				}
			}
		}

		var majorStart = pos;
		while (pos < s.length && isDigit(codeAt(s, pos))) {
			pos++;
		}
		if (pos == majorStart) {
			return Err(InvalidFormat("Missing major version"));
		}
		var major = s.substr(majorStart, pos - majorStart);
		if (major.length > 1 && codeAt(major, 0) == CODE_0) {
			if (loose) {
				major = stripLeadingZeros(major);
			} else {
				return Err(LeadingZero("major"));
			}
		}

		if (pos >= s.length || codeAt(s, pos) != CODE_DOT) {
			return Err(InvalidFormat("Expected '.' after major version"));
		}
		pos++;

		var minorStart = pos;
		while (pos < s.length && isDigit(codeAt(s, pos))) {
			pos++;
		}
		if (pos == minorStart) {
			return Err(InvalidFormat("Missing minor version"));
		}
		var minor = s.substr(minorStart, pos - minorStart);
		if (minor.length > 1 && codeAt(minor, 0) == CODE_0) {
			if (loose) {
				minor = stripLeadingZeros(minor);
			} else {
				return Err(LeadingZero("minor"));
			}
		}

		if (pos >= s.length || codeAt(s, pos) != CODE_DOT) {
			return Err(InvalidFormat("Expected '.' after minor version"));
		}
		pos++;

		var patchStart = pos;
		while (pos < s.length && isDigit(codeAt(s, pos))) {
			pos++;
		}
		if (pos == patchStart) {
			return Err(InvalidFormat("Missing patch version"));
		}
		var patch = s.substr(patchStart, pos - patchStart);
		if (patch.length > 1 && codeAt(patch, 0) == CODE_0) {
			if (loose) {
				patch = stripLeadingZeros(patch);
			} else {
				return Err(LeadingZero("patch"));
			}
		}

		var prerelease:Array<PrereleaseId> = [];
		var build:Array<String> = [];

		if (pos < s.length && codeAt(s, pos) == CODE_HYPHEN) {
			pos++;
			switch (parsePrereleaseSlice(s, pos, loose)) {
				case Ok(res):
					prerelease = res.ids;
					pos = res.nextPos;
				case Err(e):
					return Err(e);
			}
		}

		if (pos < s.length && codeAt(s, pos) == CODE_PLUS) {
			pos++;
			switch (parseBuildSlice(s, pos)) {
				case Ok(res):
					build = res.ids;
					pos = res.nextPos;
				case Err(e):
					return Err(e);
			}
		}

		if (pos != s.length) {
			return Err(InvalidCharacter(codeAt(s, pos), pos));
		}

		return Ok(new Version(major, minor, patch, prerelease, build));
	}

	static function parsePrereleaseSlice(
		s:String,
		startPos:Int,
		loose:Bool
	):Result<{ids:Array<PrereleaseId>, nextPos:Int}, SemverError> {
		var ids:Array<PrereleaseId> = [];
		var pos = startPos;

		if (pos >= s.length || codeAt(s, pos) == CODE_PLUS) {
			return Err(EmptyIdentifier("prerelease"));
		}

		while (pos < s.length) {
			var c = codeAt(s, pos);
			if (c == CODE_PLUS) {
				break;
			}
			var segStart = pos;
			while (pos < s.length && isIdentChar(codeAt(s, pos))) {
				pos++;
			}
			if (pos == segStart) {
				return Err(EmptyIdentifier("prerelease"));
			}
			var seg = s.substr(segStart, pos - segStart);
			if (isAllDigits(seg)) {
				if (seg.length > 1 && codeAt(seg, 0) == CODE_0) {
					if (loose) {
						seg = stripLeadingZeros(seg);
					} else {
						return Err(LeadingZero("prerelease"));
					}
				}
				ids.push(Numeric(seg));
			} else {
				ids.push(Alphanumeric(seg));
			}

			if (pos < s.length) {
				var nextC = codeAt(s, pos);
				if (nextC == CODE_DOT) {
					pos++;
					if (pos >= s.length || codeAt(s, pos) == CODE_PLUS) {
						return Err(EmptyIdentifier("prerelease"));
					}
				} else if (nextC == CODE_PLUS) {
					break;
				} else {
					return Err(InvalidCharacter(nextC, pos));
				}
			}
		}

		return Ok({ids: ids, nextPos: pos});
	}

	static function parseBuildSlice(
		s:String,
		startPos:Int
	):Result<{ids:Array<String>, nextPos:Int}, SemverError> {
		var ids:Array<String> = [];
		var pos = startPos;

		if (pos >= s.length) {
			return Err(EmptyIdentifier("build"));
		}

		while (pos < s.length) {
			var segStart = pos;
			while (pos < s.length && isIdentChar(codeAt(s, pos))) {
				pos++;
			}
			if (pos == segStart) {
				return Err(EmptyIdentifier("build"));
			}
			ids.push(s.substr(segStart, pos - segStart));

			if (pos < s.length) {
				var nextC = codeAt(s, pos);
				if (nextC == CODE_DOT) {
					pos++;
					if (pos >= s.length) {
						return Err(EmptyIdentifier("build"));
					}
				} else {
					return Err(InvalidCharacter(nextC, pos));
				}
			}
		}

		return Ok({ids: ids, nextPos: pos});
	}

	public static function parseRange(input:String, loose:Bool = false):Result<Range, SemverError> {
		if (input == null) {
			return Err(InvalidRange("Null range input"));
		}
		var trimmed = trimAscii(input);
		if (trimmed.length == 0) {
			var anyComp = new Comparator(Gte, new Version("0", "0", "0"));
			return Ok(new Range(input, [new RangeSet([AnyVersion], [anyComp])]));
		}

		var rawSets = splitOrSets(trimmed);
		var sets:Array<RangeSet> = [];

		for (rawSet in rawSets) {
			var cleanSet = trimAscii(rawSet);
			if (cleanSet.length == 0) {
				return Err(InvalidRange("Empty comparator set around '||'"));
			}
			switch (parseComparatorSet(cleanSet, loose)) {
				case Ok(rs):
					sets.push(rs);
				case Err(e):
					return Err(e);
			}
		}

		return Ok(new Range(input, sets));
	}

	static function splitOrSets(s:String):Array<String> {
		var parts:Array<String> = [];
		var start = 0;
		var i = 0;
		while (i < s.length) {
			if (codeAt(s, i) == CODE_PIPE && i + 1 < s.length && codeAt(s, i + 1) == CODE_PIPE) {
				parts.push(s.substr(start, i - start));
				i += 2;
				start = i;
			} else {
				i++;
			}
		}
		parts.push(s.substr(start, s.length - start));
		return parts;
	}

	static function tokenizeSpaceSeparated(s:String):Array<String> {
		var tokens:Array<String> = [];
		var i = 0;
		while (i < s.length) {
			while (i < s.length && isSpace(codeAt(s, i))) {
				i++;
			}
			if (i >= s.length) break;
			var start = i;
			while (i < s.length && !isSpace(codeAt(s, i))) {
				i++;
			}
			tokens.push(s.substr(start, i - start));
		}
		return tokens;
	}

	static function normalizeTokens(rawTokens:Array<String>):Array<String> {
		var out:Array<String> = [];
		var i = 0;
		while (i < rawTokens.length) {
			var tok = rawTokens[i];
			if ((tok == "^" || tok == "~" || tok == "~>" || tok == "<" || tok == "<=" || tok == ">" || tok == ">=" || tok == "=")
				&& i + 1 < rawTokens.length) {
				out.push(tok + rawTokens[i + 1]);
				i += 2;
			} else {
				out.push(tok);
				i++;
			}
		}
		return out;
	}

	static function parseComparatorSet(setStr:String, loose:Bool):Result<RangeSet, SemverError> {
		var tokens = normalizeTokens(tokenizeSpaceSeparated(setStr));
		if (tokens.length == 0) {
			var anyComp = new Comparator(Gte, new Version("0", "0", "0"));
			return Ok(new RangeSet([AnyVersion], [anyComp]));
		}

		if (tokens.length == 3 && tokens[1] == "-") {
			var leftRes = parsePartialVersion(tokens[0], loose);
			var rightRes = parsePartialVersion(tokens[2], loose);
			return switch ([leftRes, rightRes]) {
				case [Ok(left), Ok(right)]:
					var node = Hyphen(left, right);
					var comps = expandHyphen(left, right);
					Ok(new RangeSet([node], comps));
				case [Err(e), _]:
					Err(e);
				case [_, Err(e)]:
					Err(e);
			};
		}

		for (tok in tokens) {
			if (tok == "-") {
				return Err(InvalidRange("Invalid hyphen range syntax"));
			}
		}

		var nodes:Array<RangeNode> = [];
		var comparators:Array<Comparator> = [];

		for (tok in tokens) {
			switch (parseSingleRangeToken(tok, loose)) {
				case Ok(expanded):
					nodes.push(expanded.node);
					for (c in expanded.comparators) {
						comparators.push(c);
					}
				case Err(e):
					return Err(e);
			}
		}

		return Ok(new RangeSet(nodes, comparators));
	}

	static function parseSingleRangeToken(
		tok:String,
		loose:Bool
	):Result<{node:RangeNode, comparators:Array<Comparator>}, SemverError> {
		if (tok.length == 0) {
			return Err(InvalidRange("Empty token"));
		}

		var first = codeAt(tok, 0);

		if (first == CODE_CARET) {
			var rest = trimAscii(tok.substr(1));
			if (rest.length == 0) return Err(InvalidRange("Missing version after '^'"));
			return switch (parsePartialVersion(rest, loose)) {
				case Ok(pv):
					switch (pv.major) {
						case None:
							Ok({
								node: AnyVersion,
								comparators: [new Comparator(Gte, new Version("0", "0", "0"))]
							});
						case Some(maj):
							var node = Caret(maj, pv.minor, pv.patch, pv.prerelease);
							Ok({node: node, comparators: expandCaret(maj, pv.minor, pv.patch, pv.prerelease)});
					}
				case Err(e):
					Err(e);
			};
		}

		if (first == CODE_TILDE) {
			var offset = 1;
			if (loose && tok.length > 1 && codeAt(tok, 1) == CODE_GT) {
				offset = 2;
			}
			var rest = trimAscii(tok.substr(offset));
			if (rest.length == 0) return Err(InvalidRange("Missing version after '~'"));
			return switch (parsePartialVersion(rest, loose)) {
				case Ok(pv):
					switch (pv.major) {
						case None:
							Ok({
								node: AnyVersion,
								comparators: [new Comparator(Gte, new Version("0", "0", "0"))]
							});
						case Some(maj):
							var node = Tilde(maj, pv.minor, pv.patch, pv.prerelease);
							Ok({node: node, comparators: expandTilde(maj, pv.minor, pv.patch, pv.prerelease)});
					}
				case Err(e):
					Err(e);
			};
		}

		var op:Null<ComparatorOp> = null;
		var rest = tok;
		if (first == CODE_LT) {
			if (tok.length > 1 && codeAt(tok, 1) == CODE_EQ) {
				op = Lte;
				rest = tok.substr(2);
			} else {
				op = Lt;
				rest = tok.substr(1);
			}
		} else if (first == CODE_GT) {
			if (tok.length > 1 && codeAt(tok, 1) == CODE_EQ) {
				op = Gte;
				rest = tok.substr(2);
			} else {
				op = Gt;
				rest = tok.substr(1);
			}
		} else if (first == CODE_EQ) {
			op = Eq;
			rest = tok.substr(1);
		}

		if (op != null) {
			rest = trimAscii(rest);
			if (rest.length == 0) {
				return Err(InvalidRange("Missing version after comparator operator"));
			}
			return switch (parsePartialVersion(rest, loose)) {
				case Ok(pv):
					expandPrimitiveWithPartial(op, pv);
				case Err(e):
					Err(e);
			};
		}

		return switch (parsePartialVersion(tok, loose)) {
			case Ok(pv):
				expandBarePartial(pv);
			case Err(e):
				Err(e);
		};
	}

	public static function parsePartialVersion(input:String, loose:Bool = false):Result<PartialVersion, SemverError> {
		var s = trimAscii(input);
		if (s.length == 0) {
			return Err(InvalidRange("Empty partial version"));
		}

		var pos = 0;
		if (pos < s.length && (codeAt(s, pos) == CODE_v || codeAt(s, pos) == CODE_V_UPPER)) {
			pos++;
		}

		var majRes = readPartialPart(s, pos, loose, "major");
		var majOpt:Option<String>;
		switch (majRes) {
			case Ok(r):
				majOpt = r.value;
				pos = r.nextPos;
			case Err(e):
				return Err(e);
		}

		if (pos >= s.length) {
			return Ok(new PartialVersion(majOpt, None, None, []));
		}

		if (codeAt(s, pos) != CODE_DOT) {
			return Err(InvalidRange("Unexpected character in partial version"));
		}
		pos++;

		var minRes = readPartialPart(s, pos, loose, "minor");
		var minOpt:Option<String>;
		switch (minRes) {
			case Ok(r):
				minOpt = r.value;
				pos = r.nextPos;
			case Err(e):
				return Err(e);
		}

		if (pos >= s.length) {
			return Ok(new PartialVersion(majOpt, minOpt, None, []));
		}

		if (codeAt(s, pos) != CODE_DOT) {
			return Err(InvalidRange("Unexpected character after minor version"));
		}
		pos++;

		var patRes = readPartialPart(s, pos, loose, "patch");
		var patOpt:Option<String>;
		switch (patRes) {
			case Ok(r):
				patOpt = r.value;
				pos = r.nextPos;
			case Err(e):
				return Err(e);
		}

		var prerelease:Array<PrereleaseId> = [];
		if (pos < s.length && codeAt(s, pos) == CODE_HYPHEN) {
			pos++;
			switch (parsePrereleaseSlice(s, pos, loose)) {
				case Ok(res):
					prerelease = res.ids;
					pos = res.nextPos;
				case Err(e):
					return Err(e);
			}
		}

		if (pos < s.length && codeAt(s, pos) == CODE_PLUS) {
			pos++;
			switch (parseBuildSlice(s, pos)) {
				case Ok(res):
					pos = res.nextPos;
				case Err(e):
					return Err(e);
			}
		}

		if (pos != s.length) {
			return Err(InvalidCharacter(codeAt(s, pos), pos));
		}

		switch (majOpt) {
			case None:
				switch (minOpt) {
					case Some(_): return Err(InvalidRange("Concrete minor after wildcard major"));
					case None:
				}
				switch (patOpt) {
					case Some(_): return Err(InvalidRange("Concrete patch after wildcard major"));
					case None:
				}
				if (prerelease.length > 0) {
					return Err(InvalidRange("Prerelease attached to wildcard major"));
				}
			case Some(_):
				switch (minOpt) {
					case None:
						switch (patOpt) {
							case Some(_): return Err(InvalidRange("Concrete patch after wildcard minor"));
							case None:
						}
						if (prerelease.length > 0) {
							return Err(InvalidRange("Prerelease attached to wildcard minor"));
						}
					case Some(_):
						switch (patOpt) {
							case None:
								if (prerelease.length > 0) {
									return Err(InvalidRange("Prerelease attached to wildcard patch"));
								}
							case Some(_):
						}
				}
		}

		return Ok(new PartialVersion(majOpt, minOpt, patOpt, prerelease));
	}

	static function readPartialPart(
		s:String,
		startPos:Int,
		loose:Bool,
		partName:String
	):Result<{value:Option<String>, nextPos:Int}, SemverError> {
		if (startPos >= s.length) {
			return Err(InvalidRange("Missing " + partName + " component"));
		}
		var first = codeAt(s, startPos);
		if (isXChar(first)) {
			var next = startPos + 1;
			if (next < s.length) {
				var after = codeAt(s, next);
				if (after != CODE_DOT && after != CODE_HYPHEN && after != CODE_PLUS) {
					return Err(InvalidCharacter(after, next));
				}
			}
			return Ok({value: None, nextPos: next});
		}

		var pos = startPos;
		while (pos < s.length && isDigit(codeAt(s, pos))) {
			pos++;
		}
		if (pos == startPos) {
			return Err(InvalidRange("Invalid " + partName + " component"));
		}
		var digits = s.substr(startPos, pos - startPos);
		if (digits.length > 1 && codeAt(digits, 0) == CODE_0) {
			if (loose) {
				digits = stripLeadingZeros(digits);
			} else {
				return Err(LeadingZero(partName));
			}
		}
		return Ok({value: Some(digits), nextPos: pos});
	}

	public static function incDigits(digits:String):String {
		var codes:Array<Int> = [];
		for (i in 0...digits.length) {
			codes.push(codeAt(digits, i));
		}
		var i = codes.length - 1;
		while (i >= 0) {
			if (codes[i] < CODE_9) {
				codes[i] = codes[i] + 1;
				var buf = new StringBuf();
				for (c in codes) buf.addChar(c);
				return buf.toString();
			} else {
				codes[i] = CODE_0;
				i--;
			}
		}
		var buf = new StringBuf();
		buf.addChar(49);
		for (c in codes) buf.addChar(c);
		return buf.toString();
	}

	static function expandCaret(
		major:String,
		minorOpt:Option<String>,
		patchOpt:Option<String>,
		prerelease:Array<PrereleaseId>
	):Array<Comparator> {
		return switch ([minorOpt, patchOpt]) {
			case [None, _]:
				[
					new Comparator(Gte, new Version(major, "0", "0")),
					new Comparator(Lt, new Version(incDigits(major), "0", "0", [Numeric("0")]))
				];
			case [Some(minor), None]:
				if (major == "0") {
					[
						new Comparator(Gte, new Version("0", minor, "0")),
						new Comparator(Lt, new Version("0", incDigits(minor), "0", [Numeric("0")]))
					];
				} else {
					[
						new Comparator(Gte, new Version(major, minor, "0")),
						new Comparator(Lt, new Version(incDigits(major), "0", "0", [Numeric("0")]))
					];
				}
			case [Some(minor), Some(patch)]:
				var lower = new Version(major, minor, patch, prerelease);
				var upper = if (major != "0") {
					new Version(incDigits(major), "0", "0", [Numeric("0")]);
				} else if (minor != "0") {
					new Version("0", incDigits(minor), "0", [Numeric("0")]);
				} else {
					new Version("0", "0", incDigits(patch), [Numeric("0")]);
				};
				[
					new Comparator(Gte, lower),
					new Comparator(Lt, upper)
				];
		};
	}

	static function expandTilde(
		major:String,
		minorOpt:Option<String>,
		patchOpt:Option<String>,
		prerelease:Array<PrereleaseId>
	):Array<Comparator> {
		return switch ([minorOpt, patchOpt]) {
			case [None, _]:
				[
					new Comparator(Gte, new Version(major, "0", "0")),
					new Comparator(Lt, new Version(incDigits(major), "0", "0", [Numeric("0")]))
				];
			case [Some(minor), None]:
				[
					new Comparator(Gte, new Version(major, minor, "0")),
					new Comparator(Lt, new Version(major, incDigits(minor), "0", [Numeric("0")]))
				];
			case [Some(minor), Some(patch)]:
				[
					new Comparator(Gte, new Version(major, minor, patch, prerelease)),
					new Comparator(Lt, new Version(major, incDigits(minor), "0", [Numeric("0")]))
				];
		};
	}

	static function expandHyphen(from:PartialVersion, to:PartialVersion):Array<Comparator> {
		var comps:Array<Comparator> = [];

		switch ([from.major, from.minor, from.patch]) {
			case [None, _, _]:
				comps.push(new Comparator(Gte, new Version("0", "0", "0")));
			case [Some(maj), None, _]:
				comps.push(new Comparator(Gte, new Version(maj, "0", "0")));
			case [Some(maj), Some(min), None]:
				comps.push(new Comparator(Gte, new Version(maj, min, "0")));
			case [Some(maj), Some(min), Some(pat)]:
				comps.push(new Comparator(Gte, new Version(maj, min, pat, from.prerelease)));
		}

		switch ([to.major, to.minor, to.patch]) {
			case [None, _, _]:
			case [Some(maj), None, _]:
				comps.push(new Comparator(Lt, new Version(incDigits(maj), "0", "0", [Numeric("0")])));
			case [Some(maj), Some(min), None]:
				comps.push(new Comparator(Lt, new Version(maj, incDigits(min), "0", [Numeric("0")])));
			case [Some(maj), Some(min), Some(pat)]:
				comps.push(new Comparator(Lte, new Version(maj, min, pat, to.prerelease)));
		}

		return comps;
	}

	static function expandBarePartial(
		pv:PartialVersion
	):Result<{node:RangeNode, comparators:Array<Comparator>}, SemverError> {
		return switch ([pv.major, pv.minor, pv.patch]) {
			case [None, _, _]:
				Ok({
					node: AnyVersion,
					comparators: [new Comparator(Gte, new Version("0", "0", "0"))]
				});
			case [Some(maj), None, _]:
				Ok({
					node: XRange(Some(maj), None, None),
					comparators: [
						new Comparator(Gte, new Version(maj, "0", "0")),
						new Comparator(Lt, new Version(incDigits(maj), "0", "0", [Numeric("0")]))
					]
				});
			case [Some(maj), Some(min), None]:
				Ok({
					node: XRange(Some(maj), Some(min), None),
					comparators: [
						new Comparator(Gte, new Version(maj, min, "0")),
						new Comparator(Lt, new Version(maj, incDigits(min), "0", [Numeric("0")]))
					]
				});
			case [Some(maj), Some(min), Some(pat)]:
				var v = new Version(maj, min, pat, pv.prerelease);
				Ok({
					node: Primitive(Eq, v),
					comparators: [new Comparator(Eq, v)]
				});
		};
	}

	static function expandPrimitiveWithPartial(
		op:ComparatorOp,
		pv:PartialVersion
	):Result<{node:RangeNode, comparators:Array<Comparator>}, SemverError> {
		return switch ([pv.major, pv.minor, pv.patch]) {
			case [Some(maj), Some(min), Some(pat)]:
				var v = new Version(maj, min, pat, pv.prerelease);
				Ok({
					node: Primitive(op, v),
					comparators: [new Comparator(op, v)]
				});
			case [None, _, _]:
				switch (op) {
					case Eq | Gte | Lte:
						Ok({
							node: AnyVersion,
							comparators: [new Comparator(Gte, new Version("0", "0", "0"))]
						});
					case Lt | Gt:
						var impossible = new Version("0", "0", "0", [Numeric("0")]);
						Ok({
							node: Primitive(Lt, impossible),
							comparators: [new Comparator(Lt, impossible)]
						});
				}
			case [Some(maj), None, _]:
				switch (op) {
					case Eq:
						expandBarePartial(pv);
					case Gte:
						var v = new Version(maj, "0", "0");
						Ok({node: Primitive(Gte, v), comparators: [new Comparator(Gte, v)]});
					case Lt:
						var v = new Version(maj, "0", "0", [Numeric("0")]);
						Ok({node: Primitive(Lt, v), comparators: [new Comparator(Lt, v)]});
					case Gt:
						var v = new Version(incDigits(maj), "0", "0");
						Ok({node: Primitive(Gte, v), comparators: [new Comparator(Gte, v)]});
					case Lte:
						var v = new Version(incDigits(maj), "0", "0", [Numeric("0")]);
						Ok({node: Primitive(Lt, v), comparators: [new Comparator(Lt, v)]});
				}
			case [Some(maj), Some(min), None]:
				switch (op) {
					case Eq:
						expandBarePartial(pv);
					case Gte:
						var v = new Version(maj, min, "0");
						Ok({node: Primitive(Gte, v), comparators: [new Comparator(Gte, v)]});
					case Lt:
						var v = new Version(maj, min, "0", [Numeric("0")]);
						Ok({node: Primitive(Lt, v), comparators: [new Comparator(Lt, v)]});
					case Gt:
						var v = new Version(maj, incDigits(min), "0");
						Ok({node: Primitive(Gte, v), comparators: [new Comparator(Gte, v)]});
					case Lte:
						var v = new Version(maj, incDigits(min), "0", [Numeric("0")]);
						Ok({node: Primitive(Lt, v), comparators: [new Comparator(Lt, v)]});
				}
		};
	}
}
