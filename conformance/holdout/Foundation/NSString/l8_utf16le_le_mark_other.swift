// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l8_utf16le_le_mark_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let bytes: [UInt8] = [0xFF, 0xFE, 0x6F, 0x0, 0x6B, 0x0]
    r.record("result", onu(NSString(data: Data(bytes), encoding: NSUTF16LittleEndianStringEncoding)))
}
