// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_type_VolumeEnumerationOptions(_ r: Recorder) {
    let _: FileManager.VolumeEnumerationOptions.Type = FileManager.VolumeEnumerationOptions.self
    r.record("compiled", true)
}
