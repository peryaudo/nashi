// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_type_SearchPathDirectory(_ r: Recorder) {
    let _: FileManager.SearchPathDirectory.Type = FileManager.SearchPathDirectory.self
    r.record("compiled", true)
}
