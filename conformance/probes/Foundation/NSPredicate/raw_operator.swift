// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_raw_operator(_ r: Recorder) {
    let cases: [NSComparisonPredicate.Operator] = [.lessThan, .lessThanOrEqualTo, .greaterThan, .greaterThanOrEqualTo, .equalTo, .notEqualTo, .matches, .like, .beginsWith, .endsWith, .in, .customSelector, .contains, .between]
    let values = cases.map { $0.rawValue }
    r.record("values", values)
    r.record("roundTrip", values.map { NSComparisonPredicate.Operator(rawValue: $0)?.rawValue == $0 })
    if let largest = values.max() {
        r.record("pastLargestAccepted", NSComparisonPredicate.Operator(rawValue: largest + 1) != nil)
    }
    r.record("maxAccepted", NSComparisonPredicate.Operator(rawValue: UInt.max) != nil)
}
