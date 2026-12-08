// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a31_lossy_x_mark_y_h(_ r: Recorder) {
    // A31: the receiver is made from code units, never through a String.
    let u: [UInt16] = [0x78, 0xFEFF, 0x79]
    let x = NSString(characters: u, length: u.count)
    r.record("length", x.length)
    r.record("units", (0..<x.length).map { Int(x.character(at: $0)) })
    // For each encoding: [encoding, lossy bytes (or "nil"), lossless call is nil, canBeConverted]
    var rows: [[Any]] = []
    for e in [NSASCIIStringEncoding, NSISOLatin1StringEncoding, NSMacOSRomanStringEncoding] {
        var lossy: Any = "nil"
        if let d = x.data(using: e, allowLossyConversion: true) { lossy = d.map { Int($0) } }
        let strict = x.data(using: e, allowLossyConversion: false) == nil
        rows.append([Int(e), lossy, strict, x.canBeConverted(to: e)])
    }
    r.record("conversions", rows)
}
