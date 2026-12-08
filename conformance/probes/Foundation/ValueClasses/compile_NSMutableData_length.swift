// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.length: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_length(_ r: Recorder) {
    let f: (NSMutableData, Int) -> Int = { m, n in
        m.length = n
        return m.length
    }
    _ = f
    r.record("compiled", true)
}
