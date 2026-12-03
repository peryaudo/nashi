// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a5_lossy_macroman_planes(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    var out: [Any] = []
    for p in 1...16 {
        for u in [p << 16, (p << 16) | 0xFFFF] {
            if let d = ns(sc(u)).data(using: NSMacOSRomanStringEncoding, allowLossyConversion: true) { out.append(d.map { Int($0) }) } else { out.append(-1) }
        }
    }
    r.record("bytes", out)
}
