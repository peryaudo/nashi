// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h6_substring_with(_ r: Recorder) {
    let s = "a😀b"
    let i = s.firstIndex(of: "😀")!
    let range = NSRange(i..<s.index(after: i), in: s)
    r.record("substring", Array((s as NSString).substring(with: range).utf16).map { Int($0) })
}
