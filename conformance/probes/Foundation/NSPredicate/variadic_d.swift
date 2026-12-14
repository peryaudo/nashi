// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_d(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %d", Int32(-5))
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: -5))
}
