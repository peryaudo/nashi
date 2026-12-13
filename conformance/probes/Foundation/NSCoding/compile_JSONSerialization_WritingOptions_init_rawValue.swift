// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization.WritingOptions.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_JSONSerialization_WritingOptions_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> JSONSerialization.WritingOptions = { JSONSerialization.WritingOptions(rawValue: $0) }
    _ = f
    r.record("compiled", true)
}
