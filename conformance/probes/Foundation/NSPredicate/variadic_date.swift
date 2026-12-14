// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_date(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %@", NSDate(timeIntervalSinceReferenceDate: 100))
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: Date(timeIntervalSinceReferenceDate: 100)))
}
