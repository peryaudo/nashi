// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_trashItem_at_resultingItemURL(_ r: Recorder) {
    let _: (FileManager) -> (URL, AutoreleasingUnsafeMutablePointer<NSURL?>?) throws -> Void = FileManager.trashItem(at:resultingItemURL:)
    r.record("compiled", true)
}
