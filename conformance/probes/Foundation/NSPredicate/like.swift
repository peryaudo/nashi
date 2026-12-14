// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_like(_ r: Recorder) {
    let predicate = NSPredicate(format: "a LIKE b")
    let objects: [Any?] = [["a": "abc", "b": "a*"], ["a": "abc", "b": "*bc"], ["a": "abc", "b": "a*c"], ["a": "abc", "b": "?bc"], ["a": "abc", "b": "a?c"], ["a": "abc", "b": "ab?"], ["a": "", "b": ""], ["a": "", "b": "*"], ["a": "*", "b": "\\*"], ["a": "😀", "b": "?"], ["a": "é", "b": "?"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
