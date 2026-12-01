// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l5_init_utf8String_invalid_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func opt(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    func withC<T>(_ b: [UInt8], _ f: (UnsafePointer<CChar>) -> T) -> T {
        b.withUnsafeBufferPointer { buf in buf.baseAddress!.withMemoryRebound(to: CChar.self, capacity: b.count) { f($0) } }
    }
    let bad: [UInt8] = [0x7A, 0xFE, 0x7A, 0]
    let cut: [UInt8] = [0x7A, 0xF0, 0x9F, 0x98, 0]
    let overlong: [UInt8] = [0x7A, 0xC0, 0x80, 0x7A, 0]
    let surrogate: [UInt8] = [0x7A, 0xED, 0xA0, 0x80, 0x7A, 0]
    r.record("invalid_byte", opt(withC(bad) { NSString(utf8String: $0) }))
    r.record("truncated_sequence", opt(withC(cut) { NSString(utf8String: $0) }))
    r.record("overlong_form", opt(withC(overlong) { NSString(utf8String: $0) }))
    r.record("encoded_surrogate", opt(withC(surrogate) { NSString(utf8String: $0) }))
}
