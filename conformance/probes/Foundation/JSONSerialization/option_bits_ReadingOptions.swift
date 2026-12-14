// SPDX-License-Identifier: Apache-2.0
// U1: raw value of each documented constant.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_option_bits_ReadingOptions(_ r: Recorder) {
    r.record("mutableContainers", JSONSerialization.ReadingOptions.mutableContainers.rawValue)
    r.record("mutableLeaves", JSONSerialization.ReadingOptions.mutableLeaves.rawValue)
    r.record("fragmentsAllowed", JSONSerialization.ReadingOptions.fragmentsAllowed.rawValue)
    r.record("allowFragments", JSONSerialization.ReadingOptions.allowFragments.rawValue)
    r.record("json5Allowed", JSONSerialization.ReadingOptions.json5Allowed.rawValue)
    r.record("topLevelDictionaryAssumed", JSONSerialization.ReadingOptions.topLevelDictionaryAssumed.rawValue)
}
