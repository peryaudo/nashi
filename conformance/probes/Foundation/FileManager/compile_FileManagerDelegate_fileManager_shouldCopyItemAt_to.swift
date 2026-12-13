// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

private final class Del: NSObject, FileManagerDelegate {
    func fileManager(_ a0: FileManager, shouldCopyItemAt a1: URL, to a2: URL) -> Bool { true }
}

func probe_Foundation_FileManager_compile_FileManagerDelegate_fileManager_shouldCopyItemAt_to(_ r: Recorder) {
    let d = Del()
    let f: (FileManager, URL, URL) -> Bool = d.fileManager(_:shouldCopyItemAt:to:)
    _ = f
    r.record("compiled", true)
}
