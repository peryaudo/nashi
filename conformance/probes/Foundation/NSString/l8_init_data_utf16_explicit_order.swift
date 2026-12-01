// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l8_init_data_utf16_explicit_order(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func opt(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let beBare = Data([0x00, 0x68, 0x00, 0x69])
    let beMark = Data([0xFE, 0xFF, 0x00, 0x68, 0x00, 0x69])
    let leMark = Data([0xFF, 0xFE, 0x68, 0x00, 0x69, 0x00])
    let leBare = Data([0x68, 0x00, 0x69, 0x00])
    let all = [beBare, beMark, leMark, leBare]
    r.record("utf16_big_endian", all.map { opt(NSString(data: $0, encoding: NSUTF16BigEndianStringEncoding)) })
    r.record("utf16_little_endian", all.map { opt(NSString(data: $0, encoding: NSUTF16LittleEndianStringEncoding)) })
}
