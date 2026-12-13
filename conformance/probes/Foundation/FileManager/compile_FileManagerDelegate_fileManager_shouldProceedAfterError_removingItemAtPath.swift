// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

private final class Del: NSObject, FileManagerDelegate {
    func fileManager(_ a0: FileManager, shouldProceedAfterError a1: Error, removingItemAtPath a2: String) -> Bool { true }
}

func probe_Foundation_FileManager_compile_FileManagerDelegate_fileManager_shouldProceedAfterError_removingItemAtPath(_ r: Recorder) {
    let d = Del()
    let f: (FileManager, Error, String) -> Bool = d.fileManager(_:shouldProceedAfterError:removingItemAtPath:)
    _ = f
    r.record("compiled", true)
}
