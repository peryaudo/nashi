// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_type_ItemReplacementOptions(_ r: Recorder) {
    let _: FileManager.ItemReplacementOptions.Type = FileManager.ItemReplacementOptions.self
    r.record("compiled", true)
}
