module bhester::aoc::day_02;

import bhester::aoc::utils;

macro ichar to_val(char c) {
	switch (c) {
	case 'r': return 0;
	case 'o': return 1;
	case 'y': return 2;
	case 'g': return 3;
	case 'b': return 4;
	case 'v': return 5;
	default: return -1;
	}
}

fn sz part_one(char[] contents) {
	sz total_distance = 0;

	ichar cur_step = 0;

	foreach (c : contents) {
		ichar val = to_val(c);
		if (val < 0) {
			break;
		}

		ichar diff = val - cur_step;

		if (diff <= 0) {
			diff += 6;
		}

		cur_step = val;
		total_distance += diff;
	}

	return total_distance;
}

fn sz part_two(char[] contents) {
	sz total_distance = 0;

	sz[6] items;
	foreach (c : contents) {
		ichar val = to_val(c);
		if (val < 0) {
			break;
		}

		items[val] += 1;
	}

	ichar cur = 0;
	
	sz count_r = items[0];
	total_distance += 6 * count_r;

	for (ichar i = 5; i > 0; --i) {
		sz count = items[i];
		if (!count) {
			continue;
		}

		ichar step_distance = i - cur;
		if (step_distance < 0) {
			step_distance += 6;
		}

		sz to_add = (sz)step_distance + 6 * (count - 1);

		total_distance += to_add;
		cur = i;
	}

	return total_distance;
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
