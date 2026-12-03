// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a24_utf32be_value_110001_h(_ r: Recorder) {
    func onu(_ x: NSString?) -> [String: Any] { guard let x else { return ["nil": true] }; return ["nil": false, "units": (0..<x.length).map { Int(x.character(at: $0)) }] }
    r.record("result", onu(NSString(data: Data([0x00, 0x11, 0x00, 0x01]), encoding: NSUTF32BigEndianStringEncoding)))
}
