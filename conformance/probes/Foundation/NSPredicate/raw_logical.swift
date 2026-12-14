// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_raw_logical(_ r: Recorder) {
    let cases: [NSCompoundPredicate.LogicalType] = [.not, .and, .or]
    let values = cases.map { $0.rawValue }
    r.record("values", values)
    r.record("roundTrip", values.map { NSCompoundPredicate.LogicalType(rawValue: $0)?.rawValue == $0 })
    if let largest = values.max() {
        r.record("pastLargestAccepted", NSCompoundPredicate.LogicalType(rawValue: largest + 1) != nil)
    }
    r.record("maxAccepted", NSCompoundPredicate.LogicalType(rawValue: UInt.max) != nil)
}
