// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_ld(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %ld", Int(5_000_000_000))
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: 5_000_000_000))
}
