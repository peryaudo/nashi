// SPDX-License-Identifier: Apache-2.0
// U4: bits that no constant names, written to allowedUnits.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_allowedUnits_unknown_bits(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.allowedUnits = ByteCountFormatter.Units(rawValue: 1 << 20)
    r.record("single", f.allowedUnits.rawValue)
    f.allowedUnits = ByteCountFormatter.Units(rawValue: UInt.max)
    r.record("max", f.allowedUnits.rawValue)
}
