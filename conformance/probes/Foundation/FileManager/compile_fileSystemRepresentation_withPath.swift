// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_fileSystemRepresentation_withPath(_ r: Recorder) {
    let _: (FileManager) -> (String) -> UnsafePointer<CChar> = FileManager.fileSystemRepresentation(withPath:)
    r.record("compiled", true)
}
