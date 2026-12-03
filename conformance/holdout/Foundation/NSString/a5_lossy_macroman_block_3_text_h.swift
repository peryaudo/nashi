// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a5_lossy_macroman_block_3_text_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    let s = stride(from: 0x3037, to: 0x4000, by: 0x101).map { sc($0) }.joined()
    r.record("data", dat(ns(s).data(using: NSMacOSRomanStringEncoding, allowLossyConversion: true)))
}
