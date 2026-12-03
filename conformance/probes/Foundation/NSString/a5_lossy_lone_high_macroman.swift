// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a5_lossy_lone_high_macroman(_ r: Recorder) {
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    r.record("data", dat(fromu([0x61, 0xD800, 0x62]).data(using: NSMacOSRomanStringEncoding, allowLossyConversion: true)))
}
