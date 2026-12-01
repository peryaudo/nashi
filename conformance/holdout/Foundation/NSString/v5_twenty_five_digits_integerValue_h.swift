// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v5_twenty_five_digits_integerValue_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    r.record("integerValue", big(ns("9999999999999999999999999").integerValue))
}
