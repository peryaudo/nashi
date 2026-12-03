// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a4_latin1_decode_low(_ r: Recorder) {
    var units: [Int] = []
    var lengths: [Int] = []
    for b in 0...0x7F {
        let x = NSString(data: Data([UInt8(b)]), encoding: NSISOLatin1StringEncoding)
        lengths.append(x?.length ?? -1)
        units.append(x.map { $0.length == 1 ? Int($0.character(at: 0)) : -2 } ?? -1)
    }
    r.record("units", units)
    r.record("lengths", lengths)
}
