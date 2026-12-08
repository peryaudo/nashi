// SPDX-License-Identifier: Apache-2.0
// F11: every byte 0x80 to 0xFF as <b> in /nashi/a<b>b given to init(fileURLWithFileSystemRepresentation:isDirectory:relativeTo:). May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f11_init_domain_high(_ r: Recorder) {
    func withRaw<T>(_ raw: [UInt8], _ body: (UnsafePointer<CChar>) -> T) -> T {
        raw.withUnsafeBufferPointer { p in
            p.withMemoryRebound(to: CChar.self) { q in body(q.baseAddress!) }
        }
    }
    var values: [String] = []
    for v in UInt8(128)...UInt8(255) {
        let n = withRaw([0x2F, 0x6E, 0x61, v, 0x62, 0x00]) { NSURL(fileURLWithFileSystemRepresentation: $0, isDirectory: false, relativeTo: nil) }
        values.append(n.absoluteString ?? "nil")
    }
    r.record("absoluteStrings", values)
}
