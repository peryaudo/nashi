// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_utf8String_pointer(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cbytes(_ p: UnsafePointer<CChar>?) -> [String: Any] {
        guard let p else { return ["nil": true] }
        var out: [Int] = []
        var i = 0
        while p[i] != 0 { out.append(Int(UInt8(bitPattern: Int8(truncatingIfNeeded: p[i])))); i += 1 }
        return ["nil": false, "bytes": out]
    }
    let s = ns("abc")
    withExtendedLifetime(s) {
        let p: UnsafePointer<CChar>? = s.utf8String
        r.record("utf8String", cbytes(p))
    }
}
