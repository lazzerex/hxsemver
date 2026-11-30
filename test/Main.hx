package;

import utest.Runner;
import utest.ui.Report;

class Main {
	public static function main() {
		var runner = new Runner();
		runner.addCase(new VersionTest());
		runner.addCase(new RangeTest());
		runner.addCase(new IncTest());
		runner.addCase(new ConformanceTest());
		Report.create(runner);
		runner.run();
	}
}
