// SPDX-License-Identifier: Apache-2.0
// F11: the class method fileURL(withFileSystemRepresentation:isDirectory:relativeTo:) with a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f11_class_absolute_with_base(_ r: Recorder) {
    func withFSR<T>(_ text: String, _ body: (UnsafePointer<CChar>) -> T) -> T {
        let raw = Array(text.utf8) + [0]
        return raw.withUnsafeBufferPointer { p in
            p.withMemoryRebound(to: CChar.self) { q in body(q.baseAddress!) }
        }
    }
    let base: URL? = URL(string: "file:///nashi/a/")!
    let u = withFSR("/x/y") { NSURL.fileURL(withFileSystemRepresentation: $0, isDirectory: false, relativeTo: base) }
    r.record("relativeString", u.relativeString)
    r.record("absoluteString", u.absoluteString)
    r.record("baseURL_isNil", u.baseURL == nil)
    r.record("path", u.path)
}
