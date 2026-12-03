// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a15_notation_point_one_long_doubleValue(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("doubleValue", String(ns("0.1000000000000000055511151231257827").doubleValue))
}
