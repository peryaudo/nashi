// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t7_substrings_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func scal(_ s: String) -> [Int] { s.unicodeScalars.map { Int($0.value) } }
    let s = ns("abcdefg")
    r.record("from", [s.substring(from: 4), s.substring(from: 0), s.substring(from: 7)])
    r.record("to", [s.substring(to: 6), s.substring(to: 0), s.substring(to: 7)])
    r.record("with", [s.substring(with: NSRange(location: 3, length: 2)), s.substring(with: NSRange(location: 0, length: 7)), s.substring(with: NSRange(location: 5, length: 0))])
    let pair = ns("\u{1F44D}x")
    let cutA = pair.substring(to: 1)
    let cutB = pair.substring(from: 1)
    r.record("split_pair_utf16", [u16(cutA), u16(cutB)])
    r.record("split_pair_scalars", [scal(cutA), scal(cutB)])
    let mark = ns("o\u{308}k")
    r.record("split_mark", [u16(mark.substring(to: 1)), u16(mark.substring(from: 1))])
}
