// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l3_getCharacters_whole_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("pqr")
    var buf = [UInt16](repeating: 0xABCD, count: 8)
    buf.withUnsafeMutableBufferPointer { p in x.getCharacters(p.baseAddress!, range: NSRange(location: 0, length: 3)) }
    r.record("buffer", buf.map { Int($0) })
}
