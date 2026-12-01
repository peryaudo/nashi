// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_init_string_e_acute(_ r: Recorder) {
    let x = NSString(string: "\u{E9}")
    r.record("length", x.length)
}
