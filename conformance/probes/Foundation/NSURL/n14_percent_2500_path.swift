// SPDX-License-Identifier: Apache-2.0
// N14: a path ending in %2500 read as file path.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_n14_percent_2500_path(_ r: Recorder) {
    guard let n = NSURL(string: "file:///nashi/a%2500") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("path", n.path)
    r.record("fileSystemPath", n.fileSystemRepresentation.map { String(cString: $0) })
    var buffer = [UInt8](repeating: 0x7A, count: 32)
    let ok = buffer.withUnsafeMutableBufferPointer { b in
        b.withMemoryRebound(to: CChar.self) { q in n.getFileSystemRepresentation(q.baseAddress!, maxLength: 32) }
    }
    r.record("result", ok)
    r.record("buffer", buffer.map { Int($0) })
}
