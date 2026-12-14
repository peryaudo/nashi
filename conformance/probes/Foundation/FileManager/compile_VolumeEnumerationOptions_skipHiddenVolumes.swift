// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_VolumeEnumerationOptions_skipHiddenVolumes(_ r: Recorder) {
    func value() -> FileManager.VolumeEnumerationOptions { FileManager.VolumeEnumerationOptions.skipHiddenVolumes }
    r.record("compiled", true)
}
