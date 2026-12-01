// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e11_utf8String_nul_other_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cbytes(_ p: UnsafePointer<CChar>?) -> [String: Any] {
        guard let p else { return ["nil": true] }
        var out: [Int] = []
        var i = 0
        while p[i] != 0 { out.append(Int(UInt8(bitPattern: Int8(truncatingIfNeeded: p[i])))); i += 1 }
        return ["nil": false, "bytes": out]
    }
    let s = ns("xy\u{0}z")
    withExtendedLifetime(s) {
        r.record("utf8String", cbytes(s.utf8String))
    }
}
