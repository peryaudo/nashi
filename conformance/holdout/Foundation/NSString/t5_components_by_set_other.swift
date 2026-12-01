// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t5_components_by_set_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func strs(_ a: [String]) -> [[Int]] { a.map { $0.utf16.map { Int($0) } } }
    let set = CharacterSet(charactersIn: ";|")
    r.record("mixed", ns("x;y|z").components(separatedBy: set))
    r.record("adjacent", ns("x|;y").components(separatedBy: set))
    r.record("ends", ns("|x;").components(separatedBy: set))
    r.record("empty_set", ns("x;y").components(separatedBy: CharacterSet()))
    r.record("empty_receiver", ns("").components(separatedBy: set))
    r.record("face", strs(ns("\u{1F44D}q\u{1F44D}").components(separatedBy: CharacterSet(charactersIn: "\u{1F44D}"))))
}
