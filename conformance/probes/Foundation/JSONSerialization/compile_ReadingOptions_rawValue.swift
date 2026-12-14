// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization.ReadingOptions.rawValue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_ReadingOptions_rawValue(_ r: Recorder) {
    let path: KeyPath<JSONSerialization.ReadingOptions, UInt> = \JSONSerialization.ReadingOptions.rawValue
    _ = path
    r.record("compiled", true)
}
