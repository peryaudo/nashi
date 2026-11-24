// SPDX-License-Identifier: Apache-2.0
// init(rawValue:) with every bit set contains every option.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_init_raw_value_max(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let f = F(rawValue: UInt.max)
    r.record("keepsAllBits", f.rawValue == UInt.max)
    r.record("containsAll", f.contains([.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]))
}
