// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_resumeSyncForUbiquitousItem_at_with_completionHandler(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: (FileManager) -> (URL, NSFileManagerResumeSyncBehavior, @escaping @Sendable ((any Error)?) -> Void) -> Void = FileManager.resumeSyncForUbiquitousItem(at:with:completionHandler:)
    }
    r.record("compiled", true)
}
