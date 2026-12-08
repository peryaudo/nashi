// SPDX-License-Identifier: Apache-2.0
// G2: getFileSystemRepresentation with a buffer of maxLength 11.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_g2_exact_other(_ r: Recorder) {
    guard let n = NSURL(string: "file:///probe/xyz") else {
        r.record("unwrapped_n", false)
        return
    }
    var buffer = [UInt8](repeating: 0x7A, count: 32)
    let ok = buffer.withUnsafeMutableBufferPointer { b in
        b.withMemoryRebound(to: CChar.self) { q in n.getFileSystemRepresentation(q.baseAddress!, maxLength: 11) }
    }
    r.record("result", ok)
    r.record("buffer", buffer.map { Int($0) })
}
