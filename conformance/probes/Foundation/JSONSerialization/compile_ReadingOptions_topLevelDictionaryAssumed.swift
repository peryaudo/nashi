// SPDX-License-Identifier: Apache-2.0
// Compile probe for ReadingOptions.topLevelDictionaryAssumed.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_ReadingOptions_topLevelDictionaryAssumed(_ r: Recorder) {
    let option: JSONSerialization.ReadingOptions = .topLevelDictionaryAssumed
    _ = option
    r.record("compiled", true)
}
