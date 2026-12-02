module bhester::aoc::day_01;

import bhester::aoc::utils;
import std::collections::map;
import std::io;

fn sz read_number(char[] in) {
	assert(in.len);

	sz val = 0;
	foreach (c : in) {
		assert(ascii::is_digit(c));

		sz next = (10 * val) + (sz)(c - '0');
		assert(next >= val);

		val = next;
	}
	return val;
}

macro bool passes_test(sz count_list, sz count_val, bool test_max) {
	return test_max ? (count_list < count_val) : (count_list > count_val);
}

macro bool maybe_swap(sz* idx_a, sz* count_a, sz* idx_b, sz* count_b, bool test_max) {
	if (*idx_a == -1 || passes_test(*count_a, *count_b, test_max)) {
		sz idx = *idx_a;
		sz count = *count_a;

		*idx_a = *idx_b;
		*count_a = *count_b;

		*idx_b = idx;
		*count_b = count;

		return true;
	}
	return false;
}

macro void insert(sz idx, sz count, sz[3]* idxs, sz[3]* counts, bool test_max) {
	if ((*idxs)[2] != -1 && !passes_test((*counts)[2], count, test_max)) {
		return;
	}

	// insert/replace last
	(*idxs)[2] = idx;
	(*counts)[2] = count;

	// swap it up as necessary
	for (sz j = 2; j > 0; --j) {
		if (!maybe_swap(&(*idxs)[j-1], &(*counts)[j-1], &(*idxs)[j], &(*counts)[j], test_max)) break;
	}
}

fn sz run_part(char[] contents, bool test_max) {
	sz product;

	@pool() {
		HashMap{sz, sz} all_counts;
		LineIterator iter;

		iter.init(contents);

		while (try line = iter.next()) {
			sz val = read_number(line);
			
			sz *p_count = all_counts.get_or_create_ref(val);
			*p_count += 1;
		}

		assert(all_counts.len() >= 3);

		sz[3] idxs = {-1, -1, -1}; // QUESTION(bhester): how do I splat?
		sz[3] counts;

		foreach (entry : all_counts.iter()) {
			insert(entry.key, entry.value, &idxs, &counts, test_max);
		}

		product = idxs[0] * idxs[1] * idxs[2];

		// io::printfn("[0]: %d -- %d", idxs[0], counts[0]);
		// io::printfn("[1]: %d -- %d", idxs[1], counts[1]);
		// io::printfn("[2]: %d -- %d", idxs[2], counts[2]);
		// io::printfn("Product = %d", product);

	};

	return product;
}

macro sz part_one(char[] contents) {
	return run_part(contents, test_max: true);
}

macro sz part_two(char[] contents) {
	return run_part(contents, test_max: false);
}

fn void main(String[] args) {
	utils::@entry(args[1..]; DayPart part, char[] contents, sz* res) {
		switch (part) {
		case PART_ONE:
			*res = part_one(contents);
		case PART_TWO:
			*res = part_two(contents);
		}
	}!!;
}
