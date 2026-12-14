// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_true_structure(_ r: Recorder) {
    let predicate = NSPredicate(format: "TRUEPREDICATE")
    let valuePredicate = NSPredicate(value: true)
    r.record("baseClass", type(of: predicate) == NSPredicate.self)
    r.record("sameClassAsValueInitializer", type(of: predicate) == type(of: valuePredicate))
    r.record("comparison", predicate is NSComparisonPredicate)
    r.record("compound", predicate is NSCompoundPredicate)
}
