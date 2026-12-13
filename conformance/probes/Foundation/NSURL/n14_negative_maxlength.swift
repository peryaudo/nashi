// SPDX-License-Identifier: Apache-2.0
// N14: getFileSystemRepresentation with a negative maxLength and a sentinel byte.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_n14_negative_maxlength(_ r: Recorder) {
    guard let n = NSURL(string: "file:///nashi/ab") else {
        r.record("unwrapped_n", false)
        return
    }
    var buffer = [UInt8](repeating: 0x7A, count: 32)
    let ok = buffer.withUnsafeMutableBufferPointer { b in
        b.withMemoryRebound(to: CChar.self) { q in n.getFileSystemRepresentation(q.baseAddress!, maxLength: -1) }
    }
    r.record("result", ok)
    r.record("buffer", buffer.map { Int($0) })
}
