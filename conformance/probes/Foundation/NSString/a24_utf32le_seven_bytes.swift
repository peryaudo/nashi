// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a24_utf32le_seven_bytes(_ r: Recorder) {
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": (0..<x.length).map { Int(x.character(at: $0)) }] }
    r.record("result", onu(NSString(data: Data([0x61, 0x00, 0x00, 0x00, 0x62, 0x63, 0x64]), encoding: NSUTF32LittleEndianStringEncoding)))
}
