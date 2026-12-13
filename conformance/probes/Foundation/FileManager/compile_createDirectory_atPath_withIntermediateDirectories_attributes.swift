// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_createDirectory_atPath_withIntermediateDirectories_attributes(_ r: Recorder) {
    let f: (FileManager) -> (String, Bool, [FileAttributeKey: Any]?) throws -> Void = FileManager.createDirectory(atPath:withIntermediateDirectories:attributes:)
    _ = f
    r.record("compiled", true)
}
