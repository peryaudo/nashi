// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.EnumerationOptions.rawValue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_EnumerationOptions_rawValue(_ r: Recorder) {
    let f: (NSAttributedString.EnumerationOptions) -> UInt = { $0.rawValue }
    _ = f
    r.record("compiled", true)
}
