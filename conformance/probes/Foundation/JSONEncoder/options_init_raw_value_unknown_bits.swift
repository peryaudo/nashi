// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether init(rawValue:) keeps bits no option has.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_init_raw_value_unknown_bits(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let f = F(rawValue: 1 << 20)
    r.record("rawValue", f.rawValue)
    r.record("isEmpty", f.isEmpty)
}
