// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a3_macroman_canBeConverted_decoded(_ r: Recorder) {
    var out: [Int] = []
    for b in 0...0xFF {
        guard let x = NSString(data: Data([UInt8(b)]), encoding: NSMacOSRomanStringEncoding) else { out.append(-1); continue }
        out.append(x.canBeConverted(to: NSMacOSRomanStringEncoding) ? 1 : 0)
    }
    r.record("convertible", out)
}
