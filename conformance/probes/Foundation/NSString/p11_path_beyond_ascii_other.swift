// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p11_path_beyond_ascii_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let p = ns("/u/\u{1F600}/n\u{303}o.a\u{308}b")
    r.record("lastPathComponent", u16(p.lastPathComponent))
    r.record("pathExtension", u16(p.pathExtension))
}
