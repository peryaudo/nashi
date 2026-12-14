// SPDX-License-Identifier: Apache-2.0
// U1: raw value of each documented constant.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_option_bits_WritingOptions(_ r: Recorder) {
    r.record("prettyPrinted", JSONSerialization.WritingOptions.prettyPrinted.rawValue)
    r.record("sortedKeys", JSONSerialization.WritingOptions.sortedKeys.rawValue)
    r.record("fragmentsAllowed", JSONSerialization.WritingOptions.fragmentsAllowed.rawValue)
    r.record("withoutEscapingSlashes", JSONSerialization.WritingOptions.withoutEscapingSlashes.rawValue)
}
