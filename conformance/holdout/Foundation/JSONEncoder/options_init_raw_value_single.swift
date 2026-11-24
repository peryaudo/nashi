// SPDX-License-Identifier: Apache-2.0
// init(rawValue:) with the raw value of one option gives that option.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_init_raw_value_single(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let f = F(rawValue: F.sortedKeys.rawValue)
    r.record("equal", f == .sortedKeys)
    r.record("hasSlashes", f.contains(.withoutEscapingSlashes))
}
