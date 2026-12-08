// SPDX-License-Identifier: Apache-2.0
// C1: init(string:) of the empty string: string and length.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_c1_init_string_empty(_ r: Recorder) {
    let s = NSAttributedString(string: "")
    r.record("string", s.string)
    r.record("length", s.length)
}
