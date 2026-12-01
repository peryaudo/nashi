// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t5_components_by_set(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func strs(_ a: [String]) -> [[Int]] { a.map { $0.utf16.map { Int($0) } } }
    let set = CharacterSet(charactersIn: " ,")
    r.record("mixed", ns("a b,c").components(separatedBy: set))
    r.record("adjacent", ns("a, b").components(separatedBy: set))
    r.record("ends", ns(" a ").components(separatedBy: set))
    r.record("empty_set", ns("a b").components(separatedBy: CharacterSet()))
    r.record("empty_receiver", ns("").components(separatedBy: set))
    r.record("face", strs(ns("a\u{1F600}b").components(separatedBy: CharacterSet(charactersIn: "\u{1F600}"))))
}
