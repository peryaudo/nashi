// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(data:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_data_other(_ r: Recorder) {
    let f: (Data) -> NSData = NSData.init(data:)
    _ = f
    r.record("compiled", true)
}
