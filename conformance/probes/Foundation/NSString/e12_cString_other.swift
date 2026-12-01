// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e12_cString_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cbytes(_ p: UnsafePointer<CChar>?) -> [String: Any] {
        guard let p else { return ["nil": true] }
        var out: [Int] = []
        var i = 0
        while p[i] != 0 { out.append(Int(UInt8(bitPattern: Int8(truncatingIfNeeded: p[i])))); i += 1 }
        return ["nil": false, "bytes": out]
    }
    let a = ns("q-r")
    let b = ns("\u{FC}")
    let c = ns("")
    withExtendedLifetime([a, b, c]) {
        r.record("ascii_ascii", cbytes(a.cString(using: NSASCIIStringEncoding)))
        r.record("e_acute", [cbytes(b.cString(using: NSASCIIStringEncoding)), cbytes(b.cString(using: NSISOLatin1StringEncoding)), cbytes(b.cString(using: NSUTF8StringEncoding))])
        r.record("empty", cbytes(c.cString(using: NSUTF8StringEncoding)))
    }
}
