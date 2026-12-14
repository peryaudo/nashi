// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_getFileProviderServicesForItem_at_completionHandler(_ r: Recorder) {
    let _: (FileManager) -> (URL, @escaping @Sendable ([NSFileProviderServiceName: NSFileProviderService]?, (any Error)?) -> Void) -> Void = FileManager.getFileProviderServicesForItem(at:completionHandler:)
    r.record("compiled", true)
}
