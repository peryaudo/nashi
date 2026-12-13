// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_createDirectory_at_withIntermediateDirectories_attributes(_ r: Recorder) {
    let f: (FileManager) -> (URL, Bool, [FileAttributeKey: Any]?) throws -> Void = FileManager.createDirectory(at:withIntermediateDirectories:attributes:)
    _ = f
    r.record("compiled", true)
}
