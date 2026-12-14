// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_argument_date(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %@", argumentArray: [NSDate(timeIntervalSinceReferenceDate: 100)])
    r.record("format", predicate.predicateFormat)
}
