// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_ends(_ r: Recorder) {
    let predicate = NSPredicate(format: "a ENDSWITH b")
    let objects: [Any?] = [["a": "abc", "b": ""], ["a": "", "b": "abc"], ["a": "", "b": ""], ["a": "abc", "b": "bc"], ["a": "abc", "b": "ab"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
