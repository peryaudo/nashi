// SPDX-License-Identifier: Apache-2.0
// allowedUnits reads back the combinations written.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_set_allowedUnits(_ r: Recorder) {
    let f = ByteCountFormatter()
    var read: [UInt] = []
    let sets: [ByteCountFormatter.Units] = [.useKB, [.useMB, .useGB], .useAll, [], .useYBOrHigher]
    for units in sets {
        f.allowedUnits = units
        read.append(f.allowedUnits.rawValue)
    }
    r.record("read", read)
}
