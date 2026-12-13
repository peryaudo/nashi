// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_FileAttributeType_typeDirectory(_ r: Recorder) {
    let v: FileAttributeType = .typeDirectory
    _ = v
    r.record("compiled", true)
}
