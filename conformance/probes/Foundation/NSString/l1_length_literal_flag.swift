// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_literal_flag(_ r: Recorder) {
    let x: NSString = "\u{1F1EF}\u{1F1F5}"
    r.record("length", x.length)
}
