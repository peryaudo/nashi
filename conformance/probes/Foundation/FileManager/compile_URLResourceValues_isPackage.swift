// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_URLResourceValues_isPackage(_ r: Recorder) {
    let f: (inout URLResourceValues) -> Void = { values in
        let current: Bool? = values.isPackage
        values.isPackage = current
    }
    _ = f
    r.record("compiled", true)
}
