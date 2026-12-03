// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_literal_ascii_kinds(_ r: Recorder) {
    // Each row: typed literals of 1 to 12 code units of one kind of ASCII text.
    let kinds = ["Z", "tilde", "nine", "space", "del", "upper_A", "period", "underscore", "quote", "backslash", "tab", "descending_lower", "descending_upper", "digits_desc", "punctuation", "a_nul_a"]
    let texts: [[NSString]] = [
        ["Z", "ZZ", "ZZZ", "ZZZZ", "ZZZZZ", "ZZZZZZ", "ZZZZZZZ", "ZZZZZZZZ", "ZZZZZZZZZ", "ZZZZZZZZZZ", "ZZZZZZZZZZZ", "ZZZZZZZZZZZZ"],
        ["~", "~~", "~~~", "~~~~", "~~~~~", "~~~~~~", "~~~~~~~", "~~~~~~~~", "~~~~~~~~~", "~~~~~~~~~~", "~~~~~~~~~~~", "~~~~~~~~~~~~"],
        ["9", "99", "999", "9999", "99999", "999999", "9999999", "99999999", "999999999", "9999999999", "99999999999", "999999999999"],
        [" ", "  ", "   ", "    ", "     ", "      ", "       ", "        ", "         ", "          ", "           ", "            "],
        ["\u{7F}", "\u{7F}\u{7F}", "\u{7F}\u{7F}\u{7F}", "\u{7F}\u{7F}\u{7F}\u{7F}", "\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}", "\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}", "\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}", "\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}", "\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}", "\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}", "\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}", "\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}\u{7F}"],
        ["A", "AA", "AAA", "AAAA", "AAAAA", "AAAAAA", "AAAAAAA", "AAAAAAAA", "AAAAAAAAA", "AAAAAAAAAA", "AAAAAAAAAAA", "AAAAAAAAAAAA"],
        [".", "..", "...", "....", ".....", "......", ".......", "........", ".........", "..........", "...........", "............"],
        ["_", "__", "___", "____", "_____", "______", "_______", "________", "_________", "__________", "___________", "____________"],
        ["\"", "\"\"", "\"\"\"", "\"\"\"\"", "\"\"\"\"\"", "\"\"\"\"\"\"", "\"\"\"\"\"\"\"", "\"\"\"\"\"\"\"\"", "\"\"\"\"\"\"\"\"\"", "\"\"\"\"\"\"\"\"\"\"", "\"\"\"\"\"\"\"\"\"\"\"", "\"\"\"\"\"\"\"\"\"\"\"\""],
        ["\\", "\\\\", "\\\\\\", "\\\\\\\\", "\\\\\\\\\\", "\\\\\\\\\\\\", "\\\\\\\\\\\\\\", "\\\\\\\\\\\\\\\\", "\\\\\\\\\\\\\\\\\\", "\\\\\\\\\\\\\\\\\\\\", "\\\\\\\\\\\\\\\\\\\\\\", "\\\\\\\\\\\\\\\\\\\\\\\\"],
        ["\u{9}", "\u{9}\u{9}", "\u{9}\u{9}\u{9}", "\u{9}\u{9}\u{9}\u{9}", "\u{9}\u{9}\u{9}\u{9}\u{9}", "\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}", "\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}", "\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}", "\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}", "\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}", "\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}", "\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}\u{9}"],
        ["z", "zy", "zyx", "zyxw", "zyxwv", "zyxwvu", "zyxwvut", "zyxwvuts", "zyxwvutsr", "zyxwvutsrq", "zyxwvutsrqp", "zyxwvutsrqpo"],
        ["Z", "ZY", "ZYX", "ZYXW", "ZYXWV", "ZYXWVU", "ZYXWVUT", "ZYXWVUTS", "ZYXWVUTSR", "ZYXWVUTSRQ", "ZYXWVUTSRQP", "ZYXWVUTSRQPO"],
        ["9", "98", "987", "9876", "98765", "987654", "9876543", "98765432", "987654321", "9876543210", "98765432109", "987654321098"],
        ["!", "!#", "!#$", "!#$%", "!#$%&", "!#$%&'", "!#$%&'(", "!#$%&'()", "!#$%&'()*", "!#$%&'()*+", "!#$%&'()*+,", "!#$%&'()*+,-"],
        ["\u{0}", "a\u{0}", "a\u{0}a", "a\u{0}aa", "a\u{0}aaa", "a\u{0}aaaa", "a\u{0}aaaaa", "a\u{0}aaaaaa", "a\u{0}aaaaaaa", "a\u{0}aaaaaaaa", "a\u{0}aaaaaaaaa", "a\u{0}aaaaaaaaaa"]
    ]
    r.record("kinds", kinds)
    r.record("lengths", texts.map { $0.map { $0.length } })
    r.record("is_mutable", texts.map { $0.map { $0 is NSMutableString } })
}
