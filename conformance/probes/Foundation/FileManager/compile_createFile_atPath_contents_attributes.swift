// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_createFile_atPath_contents_attributes(_ r: Recorder) {
    let f: (FileManager) -> (String, Data?, [FileAttributeKey: Any]?) -> Bool = FileManager.createFile(atPath:contents:attributes:)
    _ = f
    r.record("compiled", true)
}
