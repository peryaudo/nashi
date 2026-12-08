// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.ReadingOptions.mappedIfSafe in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_ReadingOptions_mappedIfSafe_other(_ r: Recorder) {
    let f: NSData.ReadingOptions = [.mappedIfSafe, .uncached]
    _ = f
    r.record("compiled", true)
}
