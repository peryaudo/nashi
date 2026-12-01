// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_init_string_e_combining(_ r: Recorder) {
    let x = NSString(string: "e\u{301}")
    r.record("length", x.length)
}
