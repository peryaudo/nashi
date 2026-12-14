// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_bool(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %@", NSNumber(value: true))
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: true))
}
