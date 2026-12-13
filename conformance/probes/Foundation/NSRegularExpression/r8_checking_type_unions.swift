// SPDX-License-Identifier: Apache-2.0
// What the three unions hold.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r8_checking_type_unions(_ r: Recorder) {
    typealias T = NSTextCheckingResult.CheckingType
    r.record("all_has_regular_expression", T.allTypes.contains(.regularExpression))
    r.record("system_has_regular_expression", T.allSystemTypes.contains(.regularExpression))
    r.record("custom_has_regular_expression", T.allCustomTypes.contains(.regularExpression))
    r.record("all_is_union", T.allTypes == T.allSystemTypes.union(T.allCustomTypes))
}
