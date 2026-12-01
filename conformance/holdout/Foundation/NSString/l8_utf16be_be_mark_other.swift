// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l8_utf16be_be_mark_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let bytes: [UInt8] = [0xFE, 0xFF, 0x0, 0x6F, 0x0, 0x6B]
    r.record("result", onu(NSString(data: Data(bytes), encoding: NSUTF16BigEndianStringEncoding)))
}
