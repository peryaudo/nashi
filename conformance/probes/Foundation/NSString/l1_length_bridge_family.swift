// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_bridge_family(_ r: Recorder) {
    let s: String = "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}"
    let x = s as NSString
    r.record("length", x.length)
}
