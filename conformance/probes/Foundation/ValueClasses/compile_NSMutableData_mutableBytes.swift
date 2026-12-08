// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.mutableBytes: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_mutableBytes(_ r: Recorder) {
    let f: (NSMutableData) -> UnsafeMutableRawPointer = { $0.mutableBytes }
    _ = f
    r.record("compiled", true)
}
