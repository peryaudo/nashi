// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_init_string_family(_ r: Recorder) {
    let x = NSString(string: "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}")
    r.record("length", x.length)
}
