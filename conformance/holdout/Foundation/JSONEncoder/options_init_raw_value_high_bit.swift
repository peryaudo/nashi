// SPDX-License-Identifier: Apache-2.0
// init(rawValue:) keeps the highest bit.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_init_raw_value_high_bit(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let f = F(rawValue: 1 << 40)
    r.record("rawValue", f.rawValue)
    r.record("hasPretty", f.contains(.prettyPrinted))
}
