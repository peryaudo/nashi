// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_VolumeEnumerationOptions_init_rawValue(_ r: Recorder) {
    let _: (UInt) -> FileManager.VolumeEnumerationOptions = FileManager.VolumeEnumerationOptions.init(rawValue:)
    r.record("compiled", true)
}
