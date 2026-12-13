// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_type_FileManager(_ r: Recorder) {
    let t: FileManager.Type = FileManager.self
    _ = t
    r.record("compiled", true)
}
