// SPDX-License-Identifier: Apache-2.0
// C1: init(string:) of "abc def": string and length.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_c1_init_string_text(_ r: Recorder) {
    let s = NSAttributedString(string: "abc def")
    r.record("string", s.string)
    r.record("length", s.length)
}
