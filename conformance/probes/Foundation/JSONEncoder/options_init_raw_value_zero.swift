// SPDX-License-Identifier: Apache-2.0
// init(rawValue:) with zero is the empty set.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_init_raw_value_zero(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let f = F(rawValue: 0)
    r.record("isEmpty", f.isEmpty)
    r.record("equalsInit", f == F())
}
