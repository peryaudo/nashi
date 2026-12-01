// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v2_ideographic_space_doubleValue(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("doubleValue", String(ns("\u{3000}5").doubleValue))
}
