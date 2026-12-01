// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e4_round_trip(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func opt(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let constants: [UInt] = [NSUTF8StringEncoding, NSUTF16StringEncoding, NSUTF16BigEndianStringEncoding, NSUTF16LittleEndianStringEncoding, NSUTF32StringEncoding, NSUTF32BigEndianStringEncoding, NSUTF32LittleEndianStringEncoding]
    let text = ns("h\u{E9}\u{1F600}")
    r.record("round_trip", constants.map { e -> [String: Any] in
        guard let d = text.data(using: e) else { return ["data_nil": true] }
        return ["data_nil": false, "back": opt(NSString(data: d, encoding: e))]
    })
}
