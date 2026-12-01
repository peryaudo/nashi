// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e5_lossless_failure(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    r.record("e_acute_ascii", dat(ns("\u{E9}").data(using: NSASCIIStringEncoding)))
    r.record("japanese_latin1", dat(ns("\u{65E5}\u{672C}").data(using: NSISOLatin1StringEncoding)))
    r.record("e_acute_latin1", dat(ns("\u{E9}").data(using: NSISOLatin1StringEncoding)))
    r.record("e_acute_macroman", dat(ns("\u{E9}").data(using: NSMacOSRomanStringEncoding)))
    let high: [UInt16] = [0x61, 0xD83D]
    r.record("lone_surrogate_utf8", dat(NSString(characters: high, length: high.count).data(using: NSUTF8StringEncoding)))
}
