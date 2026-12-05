module bhester::aoc::day_05;

import bhester::aoc::utils;
import std::collections::list;
import std::collections::set;

enum ButtonKind {
	LETTER,    // [A]
	MULTIPLY,  // [*A]
	DIVIDE,    // [/A]
	REPLACE,   // [A->B
	OCTAL,     // [oct]
	BACKSPACE, // [bksp]
}

struct Button {
	ButtonKind kind;
	// one or both may be unused based on the button kind
	sz num_one;
	sz num_two;
}

fn sz replace_recursive(sz input, sz button_target, sz button_destination) {
	if (input >= 10) {
		sz upper = input / 10;
		sz lower = input % 10;

		sz new_upper = replace_recursive(upper, button_target, button_destination);
		sz new_lower = lower == button_target ? button_destination : lower;

		return 10 * new_upper + new_lower;
	} else {
		return input == button_target ? button_destination : input;
	}
}

fn sz to_octal(sz input) {
	if (input >= 8) {
		sz upper = input / 8;
		sz lower = input % 8;

		sz new_upper = to_octal(upper);
		return 10 * new_upper + lower;
	} else {
		return input;
	}
}

fn sz manipulate(sz input, Button button, bool check_output = false) {
	sz output;

	switch (button.kind) {
	case LETTER:
		output = 10 * input + button.num_one;
	case MULTIPLY:
		output = input * button.num_one;
	case DIVIDE:
		output = input / button.num_one;
	case REPLACE:
		output = replace_recursive(input, button.num_one, button.num_two);
	case OCTAL:
		output = to_octal(input);
	case BACKSPACE:
		output = input / 10;
	}

	if (check_output && output >= 10000) {
		return input;
	}
	return output;
}

fn char[] read_number(char[] source, sz* res) {
	sz num;
	char[] rest;
	foreach (idx, c : source) {
		if (!ascii::is_digit(c)) {
			rest = source[idx..];
			break;
		}

		sz dig = (sz)(c - '0');
		num = 10 * num + dig;
	}

	*res = num;
	return rest;
}

fn Button read_button(char[] button_text) {
	assert(button_text.len > 2);
	assert(button_text[0] == '[' && button_text[^1] == ']');
	
	char[] inner = button_text[1..^2];
	if (inner == "oct") {
		return {OCTAL, 0, 0};
	} else if (inner == "bksp") {
		return {BACKSPACE, 0, 0};
	}

	if (inner[0] == '*') {
		sz number_one;
		char[] rest = read_number(inner[1..], &number_one);
		assert(!rest.len);
		
		return {MULTIPLY, number_one, 0};
	} else if (inner[0] == '/') {
		sz number_one;
		char[] rest = read_number(inner[1..], &number_one);
		assert(!rest.len);
		
		return {DIVIDE, number_one, 0};
	}

	sz number_one;
	inner = read_number(inner, &number_one);
	
	if (!inner.len) {
		assert(0 <= number_one && number_one <= 9);
		return {LETTER, number_one, 0};
	}

	assert(inner.len > 2);
	assert(inner[0:2] == "->");
	inner = inner[2..];

	sz number_two;
	inner = read_number(inner, &number_two);
	assert(!inner.len);

	assert(0 <= number_one && number_one <= 9);
	assert(0 <= number_two && number_two <= 9);

	return {REPLACE, number_one, number_two};
}

fn bool run_pass(HashSet{sz}* vals, List{Button} buttons, bool check_output = false) {
	bool added_new = false;

	@pool() {
		HashSet{sz} new_vals;

		vals.@each(; val) {
			foreach (button : buttons) {
				new_vals.add(manipulate(val, button, check_output));
			}
		};

		HashSet{sz} diff = new_vals.tdifference(vals);
		if (diff.len() > 0) {
			added_new = true;
		}

		vals.add_all_from(&diff);
	};

	return added_new;
}

fn void load_buttons(List{Button}* buttons, char[] contents) {
	assert(contents.len);
	if (contents[^1] == '\n') {
		contents = contents[..^2]; // trim right
	}

	SpaceIterator iter;
	iter.init(contents);

	while (try button_text = iter.next()) {
		Button button = read_button(button_text);
		buttons.push(button);
	}
}

fn sz part_one(char[] contents) {
	sz res;

	@pool() {
		List{Button} buttons;
		HashSet{sz} vals;

		load_buttons(&buttons, contents);

		vals.add(0);
		for (sz i = 0; i < 3; ++i) {
			run_pass(&vals, buttons);
		}

		vals.@each(; val) {
			res += val;
		};
	};

	return res;
}

fn sz part_two(char[] contents) {
	sz res;

	@pool() {
		List{Button} buttons;
		HashSet{sz} vals;

		load_buttons(&buttons, contents);

		vals.add(0);
		for (;;) {
			if (!run_pass(&vals, buttons, check_output: true)) {
				break;
			}
		}

		vals.@each(; val) {
			res += val;
		};
	};

	return res;
}

fn void main(String[] args) {
	utils::@entry(args; DayPart part, char[] contents, sz* res) {
		switch (part) {
		case PART_ONE: *res = part_one(contents);
		case PART_TWO: *res = part_two(contents);
		}
	}!!;
}
