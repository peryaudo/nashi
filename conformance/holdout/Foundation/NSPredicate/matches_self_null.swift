// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_matches_self_null(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == nil")
    let objects: [Any?] = [nil, NSNull(), "present"]
    r.record("format", predicate.predicateFormat)
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
