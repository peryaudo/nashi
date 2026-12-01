// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_literal_e_combining(_ r: Recorder) {
    let x: NSString = "e\u{301}"
    r.record("length", x.length)
}
