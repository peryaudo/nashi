// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.init(capacity:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_init_capacity_other(_ r: Recorder) {
    let f: (Int) -> NSMutableData? = NSMutableData.init(capacity:)
    _ = f
    r.record("compiled", true)
}
