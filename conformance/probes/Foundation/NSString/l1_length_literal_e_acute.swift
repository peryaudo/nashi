// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_literal_e_acute(_ r: Recorder) {
    let x: NSString = "\u{E9}"
    r.record("length", x.length)
}
