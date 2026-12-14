// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_argument_set(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %@", argumentArray: [NSSet(array: [1])])
    r.record("format", predicate.predicateFormat)
}
