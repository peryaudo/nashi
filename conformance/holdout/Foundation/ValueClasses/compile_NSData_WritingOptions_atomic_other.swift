// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.WritingOptions.atomic in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_WritingOptions_atomic_other(_ r: Recorder) {
    let f: NSData.WritingOptions = [.atomic, .withoutOverwriting]
    _ = f
    r.record("compiled", true)
}
