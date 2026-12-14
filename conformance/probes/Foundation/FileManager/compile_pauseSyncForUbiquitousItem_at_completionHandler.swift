// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_pauseSyncForUbiquitousItem_at_completionHandler(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: (FileManager) -> (URL, @escaping @Sendable ((any Error)?) -> Void) -> Void = FileManager.pauseSyncForUbiquitousItem(at:completionHandler:)
    }
    r.record("compiled", true)
}
