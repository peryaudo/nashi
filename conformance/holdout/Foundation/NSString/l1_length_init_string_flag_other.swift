// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_init_string_flag_other(_ r: Recorder) {
    let x = NSString(string: "\u{1F1EB}\u{1F1F7}")
    r.record("length", x.length)
}
