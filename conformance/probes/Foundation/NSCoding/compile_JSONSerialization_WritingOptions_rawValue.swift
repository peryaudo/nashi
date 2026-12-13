// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization.WritingOptions.rawValue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_JSONSerialization_WritingOptions_rawValue(_ r: Recorder) {
    let f: (JSONSerialization.WritingOptions) -> UInt = { $0.rawValue }
    _ = f
    r.record("compiled", true)
}
