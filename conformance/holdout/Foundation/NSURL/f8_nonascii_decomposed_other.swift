// SPDX-License-Identifier: Apache-2.0
// F8: one file path through init(fileURLWithPath:isDirectory:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f8_nonascii_decomposed_other(_ r: Recorder) {
    func units(_ s: String?) -> [Int]? { s.map { $0.utf16.map { Int($0) } } }
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let n = NSURL(fileURLWithPath: "/probe/u\u{308}", isDirectory: false)
    r.record("absoluteString", absText(n))
    r.record("path", n.path)
    r.record("path_utf16", units(n.path))
    r.record("pathComponents", n.pathComponents)
}
