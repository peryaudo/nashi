// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_lf(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %lf", Double(2.25))
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: 2.25))
}
