// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e11_utf8String(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cbytes(_ p: UnsafePointer<CChar>?) -> [String: Any] {
        guard let p else { return ["nil": true] }
        var out: [Int] = []
        var i = 0
        while p[i] != 0 { out.append(Int(UInt8(bitPattern: Int8(truncatingIfNeeded: p[i])))); i += 1 }
        return ["nil": false, "bytes": out]
    }
    let a = ns("abc")
    let b = ns("\u{E9}")
    let c = ns("")
    let d = ns("a\u{0}b")
    let high: [UInt16] = [0x61, 0xD83D]
    let e = NSString(characters: high, length: high.count)
    withExtendedLifetime([a, b, c, d, e]) {
        r.record("abc", cbytes(a.utf8String))
        r.record("e_acute", cbytes(b.utf8String))
        r.record("empty", cbytes(c.utf8String))
        r.record("nul", cbytes(d.utf8String))
        r.record("lone_surrogate", cbytes(e.utf8String))
    }
}
