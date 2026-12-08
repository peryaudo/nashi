// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(contentsOfFile:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_contentsOfFile_other(_ r: Recorder) {
    let f: (String) -> NSData? = NSData.init(contentsOfFile:)
    _ = f
    r.record("compiled", true)
}
