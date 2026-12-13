// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_type_FileManagerDelegate(_ r: Recorder) {
    let t: (any FileManagerDelegate).Type = (any FileManagerDelegate).self
    _ = t
    r.record("compiled", true)
}
