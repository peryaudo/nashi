// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t4_components_by_string_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func strs(_ a: [String]) -> [[Int]] { a.map { $0.utf16.map { Int($0) } } }
    r.record("example", ns("Ann; Bob; ").components(separatedBy: "; "))
    r.record("long_separator", ns("1::2").components(separatedBy: "::"))
    r.record("separator_is_receiver", ns("--").components(separatedBy: "--"))
    r.record("empty_receiver", ns("").components(separatedBy: "x"))
    r.record("adjacent_and_ends", ns("..c..").components(separatedBy: "."))
    r.record("none", ns("q").components(separatedBy: "z"))
    r.record("overlap", ns("bbbbb").components(separatedBy: "bb"))
    r.record("spellings", [strs(ns("1\u{F1}2").components(separatedBy: "n\u{303}")), strs(ns("1n\u{303}2").components(separatedBy: "\u{F1}"))])
}
