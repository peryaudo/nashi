// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_init_string_nul(_ r: Recorder) {
    let x = NSString(string: "a\u{0}b")
    r.record("length", x.length)
}
