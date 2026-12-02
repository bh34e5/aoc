module bhester::aoc::utils;

struct LineIterator {
	char[] contents;
	sz idx;
}

fn void LineIterator.init(&self, char[] contents) {
	self.contents = contents;
}

fn char[]? LineIterator.next(&self) {
	if (self.idx == self.contents.len) {
		return NOT_FOUND~;
	}

	char[] res;
	char[] remaining = self.contents[self.idx..];
	foreach (line_len, c : remaining) {
		if (c == '\n') {
			res = remaining[:line_len];
			self.idx += line_len + 1; // include end of line
			break;
		}
	}

	if (!res.len) {
		res = remaining;
		self.idx = self.contents.len;
	}

	return res;
}
