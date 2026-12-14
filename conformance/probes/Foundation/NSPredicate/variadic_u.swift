// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_u(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %u", UInt32(4_000_000_000))
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: 4_000_000_000))
}
