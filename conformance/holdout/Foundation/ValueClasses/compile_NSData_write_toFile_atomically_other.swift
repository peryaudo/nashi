// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.write(toFile:atomically:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_write_toFile_atomically_other(_ r: Recorder) {
    let f: (NSData) -> (String, Bool) -> Bool = NSData.write(toFile:atomically:)
    _ = f
    r.record("compiled", true)
}
