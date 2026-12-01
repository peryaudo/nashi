// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l3_getCharacters_middle_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("uvwxyz")
    var buf = [UInt16](repeating: 0xABCD, count: 8)
    buf.withUnsafeMutableBufferPointer { p in x.getCharacters(p.baseAddress!, range: NSRange(location: 1, length: 4)) }
    r.record("buffer", buf.map { Int($0) })
}
