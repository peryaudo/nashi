// SPDX-License-Identifier: Apache-2.0
// F11: every byte 0x01 to 0x7F as <b> in /nashi/a<b>b given to fileURL(withFileSystemRepresentation:isDirectory:relativeTo:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f11_class_domain_ascii(_ r: Recorder) {
    func withRaw<T>(_ raw: [UInt8], _ body: (UnsafePointer<CChar>) -> T) -> T {
        raw.withUnsafeBufferPointer { p in
            p.withMemoryRebound(to: CChar.self) { q in body(q.baseAddress!) }
        }
    }
    var values: [String] = []
    for v in UInt8(1)...UInt8(127) {
        let u = withRaw([0x2F, 0x6E, 0x61, v, 0x62, 0x00]) { NSURL.fileURL(withFileSystemRepresentation: $0, isDirectory: false, relativeTo: nil) }
        values.append(u.absoluteString)
    }
    r.record("absoluteStrings", values)
}
