module bhester::aoc::day_04;

import bhester::aoc::utils;
import std::collections::list;

struct Constraint {
	char c;
	sz idx;
}

alias CList = List{Constraint};

macro sz remainder(Constraint c, sz pattern_len) => c.idx % pattern_len;

fn bool try_fill_pattern(char[] pattern, CList constraints) {
	foreach (c : constraints) {
		sz pattern_idx = remainder(c, pattern.len);
		if (pattern[pattern_idx] != 0) {
			if (pattern[pattern_idx] != c.c) {
				return false;
			}
		} else {
			pattern[pattern_idx] = c.c;
		}
	}
	return true;
}

fn sz print_len(char[] line) {
	sz pattern_len = 1;

	@pool() {
		CList constraints;
		
		foreach (idx, c : line) {
			if (c == '?') continue;
			constraints.push({c, idx});
		}

		for (;;) {
			@pool() {
				char[] pattern = mem::temp_array(char, pattern_len);
				if (try_fill_pattern(pattern, constraints)) {
					break;
				}
			};

			++pattern_len;
		}
	};

	return pattern_len;
}

fn sz part_one(char[] contents) {
	LineIterator iter;
	iter.init(contents);

	sz total_print_len;

	while (try line = iter.next()) {
		if (!line.len) continue;
		total_print_len += print_len(line);
	}

	return total_print_len;
}

fn char[] join_lines(Allocator allocator, char[] initial) {
	char[] joined;

	@pool() {
		DString builder;

		LineIterator iter;
		iter.init(initial);

		while (try line = iter.next()) {
			if (!line.len) continue;
			builder.append(line);
		}

		joined = builder.copy_str(allocator);
	};

	return joined;
}

fn sz part_two(char[] contents) {
	sz pattern_len = 0;

	@pool() {
		char[] line = join_lines(tmem, contents);
		pattern_len = print_len(line);
	};

	return pattern_len;
}

fn void main(String[] args) {
	utils::@entry(args; DayPart part, char[] contents, sz* res) {
		switch (part) {
		case PART_ONE: *res = part_one(contents);
		case PART_TWO: *res = part_two(contents);
		}
	}!!;
}
