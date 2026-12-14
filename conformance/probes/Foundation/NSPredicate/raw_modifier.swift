// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_raw_modifier(_ r: Recorder) {
    let cases: [NSComparisonPredicate.Modifier] = [.direct, .all, .any]
    let values = cases.map { $0.rawValue }
    r.record("values", values)
    r.record("roundTrip", values.map { NSComparisonPredicate.Modifier(rawValue: $0)?.rawValue == $0 })
    if let largest = values.max() {
        r.record("pastLargestAccepted", NSComparisonPredicate.Modifier(rawValue: largest + 1) != nil)
    }
    r.record("maxAccepted", NSComparisonPredicate.Modifier(rawValue: UInt.max) != nil)
}
