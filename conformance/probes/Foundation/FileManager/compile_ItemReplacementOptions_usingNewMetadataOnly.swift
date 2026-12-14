// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_ItemReplacementOptions_usingNewMetadataOnly(_ r: Recorder) {
    func value() -> FileManager.ItemReplacementOptions { FileManager.ItemReplacementOptions.usingNewMetadataOnly }
    r.record("compiled", true)
}
