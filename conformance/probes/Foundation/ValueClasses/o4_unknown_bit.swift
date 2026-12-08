// SPDX-License-Identifier: Apache-2.0
// O4: init(rawValue:) with the bit 1 << 40, which no constant has: the bit is kept.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o4_unknown_bit(_ r: Recorder) {
    let bit: UInt = 1 << 40
    r.record("search", NSData.SearchOptions(rawValue: bit).rawValue == bit)
    r.record("decoding", NSData.Base64DecodingOptions(rawValue: bit).rawValue == bit)
}
