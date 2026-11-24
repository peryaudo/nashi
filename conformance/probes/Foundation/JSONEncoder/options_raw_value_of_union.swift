// SPDX-License-Identifier: Apache-2.0
// The raw value of a union is the bitwise or of the parts.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_raw_value_of_union(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let f: F = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
    r.record("isOr", f.rawValue == F.prettyPrinted.rawValue | F.sortedKeys.rawValue | F.withoutEscapingSlashes.rawValue)
}
