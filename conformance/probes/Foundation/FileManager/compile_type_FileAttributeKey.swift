// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_type_FileAttributeKey(_ r: Recorder) {
    let t: FileAttributeKey.Type = FileAttributeKey.self
    _ = t
    r.record("compiled", true)
}
