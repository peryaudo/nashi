// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.length in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_length_other(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSMutableData, Int> = \NSMutableData.length
    _ = f
    r.record("compiled", true)
}
