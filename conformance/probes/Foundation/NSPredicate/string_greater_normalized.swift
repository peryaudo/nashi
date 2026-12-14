// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_string_greater_normalized(_ r: Recorder) {
    let predicate = NSPredicate(format: "a >[n] b")
    let objects: [Any?] = [["a": "a", "b": "B"], ["a": "b", "b": "B"], ["a": "é", "b": "e"], ["a": "é", "b": "e\u{301}"], ["a": "ß", "b": "SS"], ["a": "İ", "b": "i"], ["a": "Σ", "b": "ς"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
