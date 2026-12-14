// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_string_withFileSystemRepresentation_length(_ r: Recorder) {
    let _: (FileManager) -> (UnsafePointer<CChar>, Int) -> String = FileManager.string(withFileSystemRepresentation:length:)
    r.record("compiled", true)
}
