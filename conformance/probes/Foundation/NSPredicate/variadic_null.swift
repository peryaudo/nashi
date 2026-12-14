// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_null(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %@", NSNull())
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: NSNull()))
}
