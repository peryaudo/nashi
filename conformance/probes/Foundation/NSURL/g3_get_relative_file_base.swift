// SPDX-License-Identifier: Apache-2.0
// G3: getFileSystemRepresentation of a URL that may have no file path.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_g3_get_relative_file_base(_ r: Recorder) {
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
    guard let n = NSURL(string: "b", relativeTo: URL(string: "file:///nashi/a/")!) else {
        r.record("unwrapped_n", false)
        return
    }
    getFSR(n, 1024, 1024, "")
}
