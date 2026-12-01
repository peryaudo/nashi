// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x9_trim_then_integerValue(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("integerValue", ns(ns("\n 42 \n").trimmingCharacters(in: .whitespacesAndNewlines)).integerValue)
}
