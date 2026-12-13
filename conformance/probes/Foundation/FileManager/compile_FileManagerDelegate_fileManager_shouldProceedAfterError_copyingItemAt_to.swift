// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

private final class Del: NSObject, FileManagerDelegate {
    func fileManager(_ a0: FileManager, shouldProceedAfterError a1: Error, copyingItemAt a2: URL, to a3: URL) -> Bool { true }
}

func probe_Foundation_FileManager_compile_FileManagerDelegate_fileManager_shouldProceedAfterError_copyingItemAt_to(_ r: Recorder) {
    let d = Del()
    let f: (FileManager, Error, URL, URL) -> Bool = d.fileManager(_:shouldProceedAfterError:copyingItemAt:to:)
    _ = f
    r.record("compiled", true)
}
