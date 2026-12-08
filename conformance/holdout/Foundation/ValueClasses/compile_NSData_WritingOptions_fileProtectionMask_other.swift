// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.WritingOptions.fileProtectionMask in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_WritingOptions_fileProtectionMask_other(_ r: Recorder) {
    let f: Bool = NSData.WritingOptions.fileProtectionMask.contains(.completeFileProtection)
    _ = f
    r.record("compiled", true)
}
