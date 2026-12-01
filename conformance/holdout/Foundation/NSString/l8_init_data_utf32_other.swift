// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l8_init_data_utf32_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func opt(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let beBare = Data([0x00, 0x01, 0xF6, 0x00])
    let beMark = Data([0x00, 0x00, 0xFE, 0xFF, 0x00, 0x01, 0xF6, 0x00])
    let leMark = Data([0xFF, 0xFE, 0x00, 0x00, 0x00, 0xF6, 0x01, 0x00])
    let leBare = Data([0x00, 0xF6, 0x01, 0x00])
    let odd = Data([0x00, 0x01, 0xF6, 0x00, 0x00, 0x00])
    let all = [beBare, beMark, leMark, leBare, odd]
    r.record("utf32", all.map { opt(NSString(data: $0, encoding: NSUTF32StringEncoding)) })
    r.record("utf32_big_endian", all.map { opt(NSString(data: $0, encoding: NSUTF32BigEndianStringEncoding)) })
    r.record("utf32_little_endian", all.map { opt(NSString(data: $0, encoding: NSUTF32LittleEndianStringEncoding)) })
}
