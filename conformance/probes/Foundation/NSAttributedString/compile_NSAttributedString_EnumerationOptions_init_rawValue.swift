// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.EnumerationOptions.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSAttributedString_EnumerationOptions_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSAttributedString.EnumerationOptions = NSAttributedString.EnumerationOptions.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
