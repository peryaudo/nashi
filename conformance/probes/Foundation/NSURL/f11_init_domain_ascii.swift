// SPDX-License-Identifier: Apache-2.0
// F11: every byte 0x01 to 0x7F as <b> in /nashi/a<b>b given to init(fileURLWithFileSystemRepresentation:isDirectory:relativeTo:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f11_init_domain_ascii(_ r: Recorder) {
    func withRaw<T>(_ raw: [UInt8], _ body: (UnsafePointer<CChar>) -> T) -> T {
        raw.withUnsafeBufferPointer { p in
            p.withMemoryRebound(to: CChar.self) { q in body(q.baseAddress!) }
        }
    }
    var values: [String] = []
    for v in UInt8(1)...UInt8(127) {
        let n = withRaw([0x2F, 0x6E, 0x61, v, 0x62, 0x00]) { NSURL(fileURLWithFileSystemRepresentation: $0, isDirectory: false, relativeTo: nil) }
        values.append(n.absoluteString ?? "nil")
    }
    r.record("absoluteStrings", values)
}
