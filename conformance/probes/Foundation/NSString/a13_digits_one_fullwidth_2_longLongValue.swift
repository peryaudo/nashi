// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a13_digits_one_fullwidth_2_longLongValue(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("longLongValue", Int(ns("1\u{FF12}").longLongValue))
}
