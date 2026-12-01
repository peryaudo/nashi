// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_init_string_u_combining(_ r: Recorder) {
    let x = NSString(string: "u\u{308}")
    r.record("length", x.length)
}
