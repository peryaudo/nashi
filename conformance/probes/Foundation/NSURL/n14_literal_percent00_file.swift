// SPDX-License-Identifier: Apache-2.0
// N14: a file path with a literal %00 in its name.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_n14_literal_percent00_file(_ r: Recorder) {
    let u = URL(filePath: "/nashi/a%00")
    let n = u as NSURL
    r.record("absoluteString", u.absoluteString)
    r.record("path", u.path)
    var buffer = [UInt8](repeating: 0x7A, count: 32)
    let ok = buffer.withUnsafeMutableBufferPointer { b in
        b.withMemoryRebound(to: CChar.self) { q in n.getFileSystemRepresentation(q.baseAddress!, maxLength: 32) }
    }
    r.record("result", ok)
    r.record("buffer", buffer.map { Int($0) })
}
