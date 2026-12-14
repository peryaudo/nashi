// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_argument_swift_date(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %@", argumentArray: [Date(timeIntervalSinceReferenceDate: 200)])
    r.record("format", predicate.predicateFormat)
}
