// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l3_getCharacters_empty_range(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("abcdef")
    var buf = [UInt16](repeating: 0xABCD, count: 8)
    buf.withUnsafeMutableBufferPointer { p in x.getCharacters(p.baseAddress!, range: NSRange(location: 1, length: 0)) }
    r.record("buffer", buf.map { Int($0) })
}
