// SPDX-License-Identifier: Apache-2.0
// F11: bytes that are not UTF-8. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f11_init_invalid_utf8(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    func withRawFSR<T>(_ raw: [UInt8], _ body: (UnsafePointer<CChar>) -> T) -> T {
        raw.withUnsafeBufferPointer { p in
            p.withMemoryRebound(to: CChar.self) { q in body(q.baseAddress!) }
        }
    }
    let n = withRawFSR([0x2F, 0x6E, 0xFF, 0x00]) { NSURL(fileURLWithFileSystemRepresentation: $0, isDirectory: false, relativeTo: nil) }
    r.record("relativeString", n.relativeString)
    r.record("absoluteString", absText(n))
}
