// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k3_combination_literal_numeric(_ r: Recorder) {
    let pair: NSString.CompareOptions = [.literal, .numeric]
    r.record("rawValue", Int(pair.rawValue))
    r.record("is_union", pair.rawValue == NSString.CompareOptions.literal.rawValue | NSString.CompareOptions.numeric.rawValue)
}
