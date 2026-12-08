// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.setData(_:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_setData_other(_ r: Recorder) {
    let f: (NSMutableData) -> (Data) -> Void = NSMutableData.setData(_:)
    _ = f
    r.record("compiled", true)
}
