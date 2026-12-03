// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a12_sign_minus_newline_5_integerValue(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("integerValue", ns("-\n5").integerValue)
}
