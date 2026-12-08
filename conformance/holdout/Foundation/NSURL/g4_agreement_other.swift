// SPDX-License-Identifier: Apache-2.0
// G4: four readings of one file system representation.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_g4_agreement_other(_ r: Recorder) {
    func cText(_ p: UnsafePointer<CChar>) -> [Int] {
        var out: [Int] = []
        var i = 0
        while p[i] != 0 && i < 4096 {
            out.append(Int(UInt8(bitPattern: Int8(truncatingIfNeeded: p[i]))))
            i += 1
        }
        return out
    }
    func getFSR(_ n: NSURL, _ size: Int, _ maxLength: Int, _ p: String) {
        var buffer = [UInt8](repeating: 0x7A, count: size)
        let ok = buffer.withUnsafeMutableBufferPointer { b in
            b.withMemoryRebound(to: CChar.self) { q in
                n.getFileSystemRepresentation(q.baseAddress!, maxLength: maxLength)
            }
        }
        let end = buffer.firstIndex(of: 0) ?? buffer.count
        let text = Array(buffer[0..<end])
        r.record(p + "result", ok)
        r.record(p + "string", String(decoding: text, as: UTF8.self))
        r.record(p + "byteCount", text.count)
        r.record(p + "bytes", text.map { Int($0) })
    }
    guard let n = NSURL(string: "file:///probe/x%20y/z") else {
        r.record("unwrapped_n", false)
        return
    }
    let u = n as URL
    r.record("property", String(decoding: cText(n.fileSystemRepresentation).map { UInt8($0) }, as: UTF8.self))
    getFSR(n, 1024, 1024, "get_")
    r.record("path", n.path)
    r.record("url_withUnsafe", u.withUnsafeFileSystemRepresentation { $0.map { String(cString: $0) } })
}
