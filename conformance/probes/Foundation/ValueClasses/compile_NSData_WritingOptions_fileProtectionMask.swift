// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.WritingOptions.fileProtectionMask: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_WritingOptions_fileProtectionMask(_ r: Recorder) {
    let f: NSData.WritingOptions = .fileProtectionMask
    _ = f
    r.record("compiled", true)
}
