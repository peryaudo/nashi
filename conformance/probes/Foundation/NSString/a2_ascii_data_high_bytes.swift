// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a2_ascii_data_high_bytes(_ r: Recorder) {
    var units: [Int] = []
    var lengths: [Int] = []
    for b in 0x80...0xFF {
        let x = NSString(data: Data([UInt8(b)]), encoding: NSASCIIStringEncoding)
        lengths.append(x?.length ?? -1)
        units.append(x.map { $0.length == 1 ? Int($0.character(at: 0)) : -2 } ?? -1)
    }
    r.record("units", units)
    r.record("lengths", lengths)
}
