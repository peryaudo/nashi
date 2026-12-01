// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e4_round_trip_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func opt(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let constants: [UInt] = [NSASCIIStringEncoding, NSISOLatin1StringEncoding, NSMacOSRomanStringEncoding, NSUTF8StringEncoding, NSUnicodeStringEncoding, NSUTF16StringEncoding, NSUTF16BigEndianStringEncoding, NSUTF16LittleEndianStringEncoding, NSUTF32StringEncoding, NSUTF32BigEndianStringEncoding, NSUTF32LittleEndianStringEncoding]
    let texts = ["Z", "\u{F1}", "\u{1F44D}", "", "ok"]
    r.record("round_trip", texts.map { t -> [[String: Any]] in
        constants.map { e -> [String: Any] in
            guard let d = ns(t).data(using: e) else { return ["data_nil": true] }
            return ["data_nil": false, "back": opt(NSString(data: d, encoding: e))]
        }
    })
}
