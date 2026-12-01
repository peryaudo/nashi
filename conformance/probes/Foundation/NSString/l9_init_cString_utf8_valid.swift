// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l9_init_cString_utf8_valid(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func opt(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    func withC<T>(_ b: [UInt8], _ f: (UnsafePointer<CChar>) -> T) -> T {
        b.withUnsafeBufferPointer { buf in buf.baseAddress!.withMemoryRebound(to: CChar.self, capacity: b.count) { f($0) } }
    }
    let bytes: [UInt8] = [0x63, 0x61, 0x66, 0xC3, 0xA9, 0]
    r.record("utf8", opt(withC(bytes) { NSString(cString: $0, encoding: NSUTF8StringEncoding) }))
}
