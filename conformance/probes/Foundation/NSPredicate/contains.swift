// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_contains(_ r: Recorder) {
    let predicate = NSPredicate(format: "a CONTAINS b")
    let objects: [Any?] = [["a": "abc", "b": ""], ["a": "", "b": "abc"], ["a": "", "b": ""], ["a": "abc", "b": "b"], ["a": "abc", "b": "d"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
