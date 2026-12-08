// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.WritingOptions.completeFileProtectionUntilFirstUserAuthentication: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_WritingOptions_completeFileProtectionUntilFirstUserAuthentication(_ r: Recorder) {
    let f: NSData.WritingOptions = .completeFileProtectionUntilFirstUserAuthentication
    _ = f
    r.record("compiled", true)
}
