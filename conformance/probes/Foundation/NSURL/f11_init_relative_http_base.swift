// SPDX-License-Identifier: Apache-2.0
// F11: init(fileURLWithFileSystemRepresentation:isDirectory:relativeTo:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f11_init_relative_http_base(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    func withFSR<T>(_ text: String, _ body: (UnsafePointer<CChar>) -> T) -> T {
        let raw = Array(text.utf8) + [0]
        return raw.withUnsafeBufferPointer { p in
            p.withMemoryRebound(to: CChar.self) { q in body(q.baseAddress!) }
        }
    }
    let base: URL? = URL(string: "http://example.com/a/")!
    let n = withFSR("b/c") { NSURL(fileURLWithFileSystemRepresentation: $0, isDirectory: false, relativeTo: base) }
    r.record("relativeString", n.relativeString)
    r.record("absoluteString", absText(n))
    r.record("baseURL_isNil", n.baseURL == nil)
    r.record("path", n.path)
}
