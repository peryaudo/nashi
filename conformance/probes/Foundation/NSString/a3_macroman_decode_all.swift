// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a3_macroman_decode_all(_ r: Recorder) {
    var out: [[Int]] = []
    for b in 0...0xFF {
        let x = NSString(data: Data([UInt8(b)]), encoding: NSMacOSRomanStringEncoding)
        out.append(x.map { s in (0..<s.length).map { Int(s.character(at: $0)) } } ?? [])
    }
    r.record("units", out)
}
