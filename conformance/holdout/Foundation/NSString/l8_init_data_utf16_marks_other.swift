// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l8_init_data_utf16_marks_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func opt(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let beBare = Data([0x00, 0x6F, 0x00, 0x6B])
    let beMark = Data([0xFE, 0xFF, 0x00, 0x6F, 0x00, 0x6B])
    let leMark = Data([0xFF, 0xFE, 0x6F, 0x00, 0x6B, 0x00])
    let leBare = Data([0x6F, 0x00, 0x6B, 0x00])
    r.record("utf16_be_bare", opt(NSString(data: beBare, encoding: NSUTF16StringEncoding)))
    r.record("utf16_be_mark", opt(NSString(data: beMark, encoding: NSUTF16StringEncoding)))
    r.record("utf16_le_mark", opt(NSString(data: leMark, encoding: NSUTF16StringEncoding)))
    r.record("utf16_le_bare", opt(NSString(data: leBare, encoding: NSUTF16StringEncoding)))
}
