// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_x(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %x", UInt32(31))
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: 31))
}
