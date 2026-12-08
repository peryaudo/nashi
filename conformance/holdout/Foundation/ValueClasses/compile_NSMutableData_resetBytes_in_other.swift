// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.resetBytes(in:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_resetBytes_in_other(_ r: Recorder) {
    let f: (NSMutableData) -> (NSRange) -> Void = NSMutableData.resetBytes(in:)
    _ = f
    r.record("compiled", true)
}
