// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variadic_string(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == %@", "tag" as NSString)
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: "tag"))
}
