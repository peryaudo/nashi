// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_startDownloadingUbiquitousItem_at(_ r: Recorder) {
    let _: (FileManager) -> (URL) throws -> Void = FileManager.startDownloadingUbiquitousItem(at:)
    r.record("compiled", true)
}
