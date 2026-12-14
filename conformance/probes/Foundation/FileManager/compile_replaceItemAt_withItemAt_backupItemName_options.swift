// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_replaceItemAt_withItemAt_backupItemName_options(_ r: Recorder) {
    let _: (FileManager) -> (URL, URL, String?, FileManager.ItemReplacementOptions) throws -> URL? = FileManager.replaceItemAt(_:withItemAt:backupItemName:options:)
    r.record("compiled", true)
}
