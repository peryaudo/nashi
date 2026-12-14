// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_f(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %f", Double(1.25))
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: 1.25))
}
