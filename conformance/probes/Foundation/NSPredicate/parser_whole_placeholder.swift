// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_whole_placeholder(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "SELF == %@", argumentArray: ["TRUEPREDICATE"])
    r.record("format", predicate.predicateFormat)
}
