package hxsemver;

enum ComparatorOp {
	Eq;
	Lt;
	Lte;
	Gt;
	Gte;
}

class Comparator {
	public final op:ComparatorOp;
	public final version:Version;

	public function new(op:ComparatorOp, version:Version) {
		this.op = op;
		this.version = version;
	}

	public function test(v:Version):Bool {
		var cmp = Version.compare(v, this.version);
		return switch (this.op) {
			case Eq: cmp == 0;
			case Lt: cmp < 0;
			case Lte: cmp <= 0;
			case Gt: cmp > 0;
			case Gte: cmp >= 0;
		};
	}

	public function toString():String {
		var prefix = switch (this.op) {
			case Eq: "";
			case Lt: "<";
			case Lte: "<=";
			case Gt: ">";
			case Gte: ">=";
		};
		return prefix + this.version.toString();
	}
}
