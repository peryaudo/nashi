// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_literal_one_unit_outside_ascii(_ r: Recorder) {
    // Each row: typed literals of 1 to 12 code units, all "b" but one unit outside ASCII last.
    let kinds = ["e_acute_last", "u_80_last", "u_FF_last", "u_100_last", "u_FFFD_last"]
    let texts: [[NSString]] = [
        ["\u{E9}", "b\u{E9}", "bb\u{E9}", "bbb\u{E9}", "bbbb\u{E9}", "bbbbb\u{E9}", "bbbbbb\u{E9}", "bbbbbbb\u{E9}", "bbbbbbbb\u{E9}", "bbbbbbbbb\u{E9}", "bbbbbbbbbb\u{E9}", "bbbbbbbbbbb\u{E9}"],
        ["\u{80}", "b\u{80}", "bb\u{80}", "bbb\u{80}", "bbbb\u{80}", "bbbbb\u{80}", "bbbbbb\u{80}", "bbbbbbb\u{80}", "bbbbbbbb\u{80}", "bbbbbbbbb\u{80}", "bbbbbbbbbb\u{80}", "bbbbbbbbbbb\u{80}"],
        ["\u{FF}", "b\u{FF}", "bb\u{FF}", "bbb\u{FF}", "bbbb\u{FF}", "bbbbb\u{FF}", "bbbbbb\u{FF}", "bbbbbbb\u{FF}", "bbbbbbbb\u{FF}", "bbbbbbbbb\u{FF}", "bbbbbbbbbb\u{FF}", "bbbbbbbbbbb\u{FF}"],
        ["\u{100}", "b\u{100}", "bb\u{100}", "bbb\u{100}", "bbbb\u{100}", "bbbbb\u{100}", "bbbbbb\u{100}", "bbbbbbb\u{100}", "bbbbbbbb\u{100}", "bbbbbbbbb\u{100}", "bbbbbbbbbb\u{100}", "bbbbbbbbbbb\u{100}"],
        ["\u{FFFD}", "b\u{FFFD}", "bb\u{FFFD}", "bbb\u{FFFD}", "bbbb\u{FFFD}", "bbbbb\u{FFFD}", "bbbbbb\u{FFFD}", "bbbbbbb\u{FFFD}", "bbbbbbbb\u{FFFD}", "bbbbbbbbb\u{FFFD}", "bbbbbbbbbb\u{FFFD}", "bbbbbbbbbbb\u{FFFD}"]
    ]
    r.record("kinds", kinds)
    r.record("lengths", texts.map { $0.map { $0.length } })
    r.record("is_mutable", texts.map { $0.map { $0 is NSMutableString } })
}
