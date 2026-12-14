// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization.WritingOptions.rawValue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_WritingOptions_rawValue(_ r: Recorder) {
    let path: KeyPath<JSONSerialization.WritingOptions, UInt> = \JSONSerialization.WritingOptions.rawValue
    _ = path
    r.record("compiled", true)
}
