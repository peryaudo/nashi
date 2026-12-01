// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l9_init_cString_ascii_high(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func opt(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    func withC<T>(_ b: [UInt8], _ f: (UnsafePointer<CChar>) -> T) -> T {
        b.withUnsafeBufferPointer { buf in buf.baseAddress!.withMemoryRebound(to: CChar.self, capacity: b.count) { f($0) } }
    }
    let bytes: [UInt8] = [0x61, 0xE9, 0x62, 0]
    r.record("ascii", opt(withC(bytes) { NSString(cString: $0, encoding: NSASCIIStringEncoding) }))
}
