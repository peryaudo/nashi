// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k3_combination(_ r: Recorder) {
    let pair: NSString.CompareOptions = [.caseInsensitive, .backwards]
    r.record("rawValue", Int(pair.rawValue))
    r.record("is_union", pair.rawValue == NSString.CompareOptions.caseInsensitive.rawValue | NSString.CompareOptions.backwards.rawValue)
}
