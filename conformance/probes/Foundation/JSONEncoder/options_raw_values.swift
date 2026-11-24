// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the raw values of the three options.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_raw_values(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    r.record("prettyPrinted", F.prettyPrinted.rawValue)
    r.record("sortedKeys", F.sortedKeys.rawValue)
    r.record("withoutEscapingSlashes", F.withoutEscapingSlashes.rawValue)
}
