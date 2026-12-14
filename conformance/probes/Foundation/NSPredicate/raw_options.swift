// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_raw_options(_ r: Recorder) {
    let cases: [NSComparisonPredicate.Options] = [.caseInsensitive, .diacriticInsensitive, .normalized]
    let values = cases.map { $0.rawValue }
    r.record("values", values)
    r.record("combined", NSComparisonPredicate.Options(cases).rawValue)
    r.record("max", String(NSComparisonPredicate.Options(rawValue: UInt.max).rawValue))
}
