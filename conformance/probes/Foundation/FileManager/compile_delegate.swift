// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_delegate(_ r: Recorder) {
    let p: ReferenceWritableKeyPath<FileManager, (any FileManagerDelegate)?> = \FileManager.delegate
    _ = p
    r.record("compiled", true)
}
