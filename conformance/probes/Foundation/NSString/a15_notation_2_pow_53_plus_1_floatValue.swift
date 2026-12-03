// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a15_notation_2_pow_53_plus_1_floatValue(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("floatValue", String(ns("9007199254740993").floatValue))
}
