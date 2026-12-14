// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_getRelationship_ofDirectoryAt_toItemAt(_ r: Recorder) {
    let _: (FileManager) -> (UnsafeMutablePointer<FileManager.URLRelationship>, URL, URL) throws -> Void = FileManager.getRelationship(_:ofDirectoryAt:toItemAt:)
    r.record("compiled", true)
}
