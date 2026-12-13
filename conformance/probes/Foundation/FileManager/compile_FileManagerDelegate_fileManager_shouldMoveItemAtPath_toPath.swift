// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_FileManagerDelegate_fileManager_shouldMoveItemAtPath_toPath(_ r: Recorder) {
    let f: (any FileManagerDelegate) -> (FileManager, String, String) -> Bool = FileManagerDelegate.fileManager(_:shouldMoveItemAtPath:toPath:)
    _ = f
    r.record("compiled", true)
}
