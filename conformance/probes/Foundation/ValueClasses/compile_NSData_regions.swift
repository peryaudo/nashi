// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.regions: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_regions(_ r: Recorder) {
    let f: (NSData) -> [Data] = { $0.regions }
    _ = f
    r.record("compiled", true)
}
