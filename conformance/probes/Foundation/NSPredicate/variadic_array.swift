// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_array(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %@", [1, 2] as NSArray)
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: [1, 2]))
}
