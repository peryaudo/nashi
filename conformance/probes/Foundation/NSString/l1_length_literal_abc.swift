// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_literal_abc(_ r: Recorder) {
    let x: NSString = "abc"
    r.record("length", x.length)
}
