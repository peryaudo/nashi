// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_begins(_ r: Recorder) {
    let predicate = NSPredicate(format: "a BEGINSWITH b")
    let objects: [Any?] = [["a": "abc", "b": ""], ["a": "", "b": "abc"], ["a": "", "b": ""], ["a": "abc", "b": "ab"], ["a": "abc", "b": "bc"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
