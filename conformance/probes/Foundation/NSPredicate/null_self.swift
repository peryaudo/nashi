// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_null_self(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == nil")
    let objects: [Any?] = [nil, NSNull(), 1]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
