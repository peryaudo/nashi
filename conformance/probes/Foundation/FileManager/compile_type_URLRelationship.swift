// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_type_URLRelationship(_ r: Recorder) {
    let _: FileManager.URLRelationship.Type = FileManager.URLRelationship.self
    r.record("compiled", true)
}
