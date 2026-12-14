// SPDX-License-Identifier: Apache-2.0
// allowedUnits read back with other sets and unnamed bits.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_allowed_reads_back(_ r: Recorder) {
    let f = ByteCountFormatter()
    var read: [UInt] = []
    let sets: [ByteCountFormatter.Units] = [[.useBytes, .useEB], ByteCountFormatter.Units(rawValue: 0x8000_0000), ByteCountFormatter.Units(rawValue: 0x1_0002)]
    for units in sets {
        f.allowedUnits = units
        read.append(f.allowedUnits.rawValue)
    }
    r.record("read", read)
}
