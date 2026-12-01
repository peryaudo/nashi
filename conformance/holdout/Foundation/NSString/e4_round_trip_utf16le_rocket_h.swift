// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e4_round_trip_utf16le_rocket_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": units(x)] }
    let d = ns("\u{1F680}").data(using: NSUTF16LittleEndianStringEncoding)
    r.record("data_nil", d == nil)
    if let d { r.record("back", onu(NSString(data: d, encoding: NSUTF16LittleEndianStringEncoding))) }
}
