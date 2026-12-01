// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t7_substring_with_split_pair(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func scal(_ s: String) -> [Int] { s.unicodeScalars.map { Int($0.value) } }
    let s = ns("a\u{1F600}b").substring(with: NSRange(location: 2, length: 2))
    r.record("utf16", u16(s))
    r.record("scalars", scal(s))
}
