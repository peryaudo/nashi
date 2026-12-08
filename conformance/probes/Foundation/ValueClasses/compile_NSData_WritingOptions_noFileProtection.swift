// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.WritingOptions.noFileProtection: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_WritingOptions_noFileProtection(_ r: Recorder) {
    let f: NSData.WritingOptions = .noFileProtection
    _ = f
    r.record("compiled", true)
}
