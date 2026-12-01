// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_init_string_face(_ r: Recorder) {
    let x = NSString(string: "\u{1F600}")
    r.record("length", x.length)
}
