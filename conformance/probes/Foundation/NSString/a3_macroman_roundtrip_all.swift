// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a3_macroman_roundtrip_all(_ r: Recorder) {
    var out: [Any] = []
    for b in 0...0xFF {
        guard let x = NSString(data: Data([UInt8(b)]), encoding: NSMacOSRomanStringEncoding) else { out.append(-1); continue }
        out.append(x.data(using: NSMacOSRomanStringEncoding).map { $0.map { Int($0) } } ?? [])
    }
    r.record("bytes", out)
}
