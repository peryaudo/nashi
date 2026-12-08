// SPDX-License-Identifier: Apache-2.0
// O4: init(rawValue:) with the bit 1 << 33: the bit is kept.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o4_unknown_bit_other(_ r: Recorder) {
    let bit: UInt = 1 << 33
    r.record("reading", NSData.ReadingOptions(rawValue: bit).rawValue == bit)
    r.record("writing", NSData.WritingOptions(rawValue: bit).rawValue == bit)
}
