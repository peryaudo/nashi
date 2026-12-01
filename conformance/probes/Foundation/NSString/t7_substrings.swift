// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t7_substrings(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func scal(_ s: String) -> [Int] { s.unicodeScalars.map { Int($0.value) } }
    let s = ns("hello")
    r.record("from", [s.substring(from: 2), s.substring(from: 0), s.substring(from: 5)])
    r.record("to", [s.substring(to: 2), s.substring(to: 0), s.substring(to: 5)])
    r.record("with", [s.substring(with: NSRange(location: 1, length: 3)), s.substring(with: NSRange(location: 0, length: 5)), s.substring(with: NSRange(location: 2, length: 0))])
    let pair = ns("a\u{1F600}b")
    let cutA = pair.substring(to: 2)
    let cutB = pair.substring(from: 2)
    r.record("split_pair_utf16", [u16(cutA), u16(cutB)])
    r.record("split_pair_scalars", [scal(cutA), scal(cutB)])
    let mark = ns("xe\u{301}")
    r.record("split_mark", [u16(mark.substring(to: 2)), u16(mark.substring(from: 2))])
}
