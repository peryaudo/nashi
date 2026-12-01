// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v6_floatValue(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("values", ["3.4e39", "0.1", "16777217", "-3.4e39"].map { String(ns($0).floatValue) })
}
