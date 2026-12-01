// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t5_set_beyond_bmp(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let set = CharacterSet(charactersIn: "\u{1F600}")
    r.record("pieces", ns("a\u{1F600}b").components(separatedBy: set).map { u16($0) })
}
