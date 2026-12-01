// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_init_string_abc(_ r: Recorder) {
    let x = NSString(string: "abc")
    r.record("length", x.length)
}
