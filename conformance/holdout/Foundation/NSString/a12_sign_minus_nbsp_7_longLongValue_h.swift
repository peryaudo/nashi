// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a12_sign_minus_nbsp_7_longLongValue_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("longLongValue", Int(ns("-\u{A0}7").longLongValue))
}
