// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_replaceItem_at_withItemAt_backupItemName_options_resultingItemURL(_ r: Recorder) {
    let _: (FileManager) -> (URL, URL, String?, FileManager.ItemReplacementOptions, AutoreleasingUnsafeMutablePointer<NSURL?>?) throws -> Void = FileManager.replaceItem(at:withItemAt:backupItemName:options:resultingItemURL:)
    r.record("compiled", true)
}
