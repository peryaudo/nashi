// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a15_notation_above_max_doubleValue(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("doubleValue", String(ns("1.7976931348623159e308").doubleValue))
}
