module bhester::aoc::utils;

struct SplitIterator<CHAR> {
	char[] contents;
	sz idx;
}

alias LineIterator = SplitIterator{'\n'};
alias SpaceIterator = SplitIterator{' '};

fn void SplitIterator.init(&self, char[] contents) {
	self.contents = contents;
}

fn char[]? SplitIterator.next(&self) {
	if (self.idx == self.contents.len) {
		return NOT_FOUND~;
	}

	char[] res;
	char[] remaining = self.contents[self.idx..];
	foreach (slice_len, c : remaining) {
		if (c == CHAR) {
			res = remaining[:slice_len];
			self.idx += slice_len + 1; // include end of slice
			break;
		}
	}

	if (!res.len) {
		res = remaining;
		self.idx = self.contents.len;
	}

	return res;
}
