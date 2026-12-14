// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_i(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %i", Int32(7))
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: 7))
}
