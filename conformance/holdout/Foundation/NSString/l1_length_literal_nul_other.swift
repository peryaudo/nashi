// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_literal_nul_other(_ r: Recorder) {
    let x: NSString = "xy\u{0}z"
    r.record("length", x.length)
}
