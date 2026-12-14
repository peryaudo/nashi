// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_argument_array(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %@", argumentArray: [NSArray(array: [1, 2])])
    r.record("format", predicate.predicateFormat)
}
