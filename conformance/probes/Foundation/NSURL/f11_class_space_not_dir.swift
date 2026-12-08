// SPDX-License-Identifier: Apache-2.0
// F11: the class method fileURL(withFileSystemRepresentation:isDirectory:relativeTo:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f11_class_space_not_dir(_ r: Recorder) {
    func withFSR<T>(_ text: String, _ body: (UnsafePointer<CChar>) -> T) -> T {
        let raw = Array(text.utf8) + [0]
        return raw.withUnsafeBufferPointer { p in
            p.withMemoryRebound(to: CChar.self) { q in body(q.baseAddress!) }
        }
    }
    let u = withFSR("/nashi/a b") { NSURL.fileURL(withFileSystemRepresentation: $0, isDirectory: false, relativeTo: nil) }
    r.record("relativeString", u.relativeString)
    r.record("absoluteString", u.absoluteString)
    r.record("baseURL_isNil", u.baseURL == nil)
    r.record("path", u.path)
}
