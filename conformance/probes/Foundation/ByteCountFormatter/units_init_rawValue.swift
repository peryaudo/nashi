// SPDX-License-Identifier: Apache-2.0
// init(rawValue:) keeps any bits and compares by them.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_units_init_rawValue(_ r: Recorder) {
    let raws: [UInt] = [0, 1, 6, 0xFF00, 0xFFFF, 0x1_0000, UInt.max]
    r.record("kept", raws.map { ByteCountFormatter.Units(rawValue: $0).rawValue })
    r.record("kbmb", ByteCountFormatter.Units(rawValue: 6) == [.useKB, .useMB])
}
