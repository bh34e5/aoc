module bhester::aoc::day_03;

import bhester::aoc::utils;
import std::collections::list;

struct Index {
	sz row;
	sz col;
}

struct Square {
	Index ul;
	sz dx;
	sz dy;
}

macro Index Square.upper_left(&self) => self.ul;
macro Index Square.upper_right(&self) => {self.ul.row + self.dy, self.ul.col + self.dx};
macro Index Square.lower_left(&self) => {self.ul.row + self.dx, self.ul.col - self.dy};
macro Index Square.lower_right(&self) => {self.ul.row + self.dx + self.dy, self.ul.col + self.dx - self.dy};

struct Map {
	sz width;
	List{char[]} contents;
}

fn char Map.at_idx(&self, Index index) {
	assert(index.row >= 0 && index.row < self.contents.len());
	assert(index.col >= 0 && index.col < self.width);

	return self.contents[index.row][index.col];
}

fn bool Map.in_bounds(&self, Index index) {
	if (!(index.row >= 0 && index.row < self.contents.len())) return false;
	if (!(index.col >= 0 && index.col < self.width)) return false;
	return true;
}

fn bool Map.defines_square(&self, Index index, sz dx, sz dy) {
	assert(dx > 0);
	assert(dy >= 0);

	Square square = {index, dx, dy};
	Index test;

	test = square.upper_left();
	if (!self.in_bounds(test) || self.at_idx(test) != '#') return false;

	test = square.upper_right();
	if (!self.in_bounds(test) || self.at_idx(test) != '#') return false;

	test = square.lower_left();
	if (!self.in_bounds(test) || self.at_idx(test) != '#') return false;

	test = square.lower_right();
	if (!self.in_bounds(test) || self.at_idx(test) != '#') return false;

	return true;
}

fn Map build_map(char[] contents, Allocator allocator) {
	Map map;
	map.contents.init(allocator);

	LineIterator iter;
	iter.init(contents);

	char[] first_line = iter.next()!!;
	foreach (c : first_line) {
		assert(c == '.' || c == '#');
	}

	sz line_len = first_line.len;

	map.contents.push(first_line);
	while (try line = iter.next()) {
		if (!line.len) {
			continue;
		}

		assert(line.len == line_len);
		foreach (c : line) {
			assert(c == '.' || c == '#');
		}

		map.contents.push(line);
	}

	map.width = line_len;
	return map;
}

fn sz part_one(Map map) {
	sz square_count = 0;

	// this over-iterates. checks things that cannot be in bounds
	for (sz row = 0; row < map.contents.len(); ++row) {
		for (sz col = 0; col < map.width; ++col) {
			sz remaining_cols = map.width - col;

			for (sz dx = 1; dx <= remaining_cols; ++dx) {
				if (map.defines_square({row, col}, dx, dy: 0)) {
					++square_count;
				}
			}
		}
	}

	return square_count;
}

fn sz part_two(Map map) {
	sz square_count = 0;

	// this over-iterates. checks things that cannot be in bounds
	for (sz row = 0; row < map.contents.len(); ++row) {
		sz remaining_rows = map.contents.len() - row;

		for (sz col = 0; col < map.width; ++col) {
			sz remaining_cols = map.width - col;

			for (sz dy = 0; dy <= remaining_rows; ++dy) {
				for (sz dx = 1; dx <= remaining_cols; ++dx) {
					if (map.defines_square({row, col}, dx, dy)) {
						++square_count;
					}
				}
			} 
		}
	}

	return square_count;
}

fn void main(String[] args) {
	utils::@entry(args; DayPart part, char[] contents, sz* res) {
		@pool() {
			Map map = build_map(contents, tmem);

			switch (part) {
			case PART_ONE:
				*res = part_one(map);
			case PART_TWO:
				*res = part_two(map);
			}
		};
	}!!;
}
