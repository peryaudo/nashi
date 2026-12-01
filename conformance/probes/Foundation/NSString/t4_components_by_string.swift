// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t4_components_by_string(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func strs(_ a: [String]) -> [[Int]] { a.map { $0.utf16.map { Int($0) } } }
    r.record("example", ns(", Norman, Stanley, Fletcher").components(separatedBy: ", "))
    r.record("long_separator", ns("a<->b<->c").components(separatedBy: "<->"))
    r.record("separator_is_receiver", ns("ab").components(separatedBy: "ab"))
    r.record("empty_receiver", ns("").components(separatedBy: ","))
    r.record("adjacent_and_ends", ns(",a,,b,").components(separatedBy: ","))
    r.record("none", ns("abc").components(separatedBy: ","))
    r.record("overlap", ns("aaa").components(separatedBy: "aa"))
    r.record("spellings", [strs(ns("x\u{E9}y").components(separatedBy: "e\u{301}")), strs(ns("xe\u{301}y").components(separatedBy: "\u{E9}"))])
}
