// SPDX-License-Identifier: Apache-2.0
// X2: init(scheme:host:path:) with the file scheme against init(fileURLWithPath:isDirectory:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_x2_file_against_init(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let a = NSURL(scheme: NSURLFileScheme, host: nil, path: "/nashi/a b")
    let b = NSURL(fileURLWithPath: "/nashi/a b", isDirectory: false)
    r.record("isNil", a == nil)
    r.record("isEqual", a.map { $0.isEqual(b) })
    r.record("scheme_absoluteString", absText(a))
    r.record("file_absoluteString", absText(b))
}
