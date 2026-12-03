module bhester::aoc::utils;

import std::io::file;
import std::time::clock;

excuse {
	INVALID_INPUT,
}

enum DayPart {
	PART_ONE,
	PART_TWO,
}

macro DayPart? part_from_num(char part_num) {
	switch (part_num) {
	case 1: return PART_ONE;
	case 2: return PART_TWO;
	default: return INVALID_INPUT~;
	}
}

fn char? parse_char(String input) {
	char val = 0;
	foreach (c : input) {
		if (!ascii::is_digit(c)) {
			return INVALID_INPUT~;
		}

		char d = c - '0';
		char next = (10 * val) + d;

		if (next < val) {
			return INVALID_INPUT~;
		}

		val = next;
	}
	return val;
}

macro void? @entry(String[] args; @body(DayPart part, char[] input, sz* res)) {
	args = args[1..]; // skip program name
	if (args.len > 3) {
		return INVALID_INPUT~;
	}

	DayPart part = PART_ONE;
	String input_file;

	if (args.len == 2) {
		String part_str = args[0];
		char part_num = parse_char(part_str)!;

		part = part_from_num(part_num)!;
		input_file = args[1];
	} else if (args.len == 1) {
		if (try num = parse_char(args[0])) {
			part = part_from_num(num)!;
		} else {
			input_file = args[0];
		}
	}

	if (!input_file.len) {
		input_file = "input.txt";
		// TODO(bhester): build something to automatically fetch the contents?
	}

	@pool() {
		sz res;
		char[] input = file::load(tmem, input_file)!;

		Clock clock = clock::now();
 		@body(part, input, &res);

		NanoDuration diff = clock.mark();
		io::printfn("[INFO] Result = %d", res);
		io::printfn("[INFO] Completed in %s", diff);
	};
}
