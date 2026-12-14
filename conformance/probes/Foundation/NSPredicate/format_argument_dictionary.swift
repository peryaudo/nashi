// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_argument_dictionary(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %@", argumentArray: [NSDictionary(dictionary: ["key": 1])])
    r.record("format", predicate.predicateFormat)
}
