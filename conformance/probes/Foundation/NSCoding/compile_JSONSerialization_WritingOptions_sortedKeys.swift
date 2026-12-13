// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization.WritingOptions.sortedKeys: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_JSONSerialization_WritingOptions_sortedKeys(_ r: Recorder) {
    let value: JSONSerialization.WritingOptions = JSONSerialization.WritingOptions.sortedKeys
    _ = value
    r.record("compiled", true)
}
