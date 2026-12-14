// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_uploadLocalVersionOfUbiquitousItem_at_withConflictResolutionPolicy_completionHandler(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: (FileManager) -> (URL, NSFileManagerUploadLocalVersionConflictPolicy, @escaping @Sendable (NSFileVersion?, (any Error)?) -> Void) -> Void = FileManager.uploadLocalVersionOfUbiquitousItem(at:withConflictResolutionPolicy:completionHandler:)
    }
    r.record("compiled", true)
}
