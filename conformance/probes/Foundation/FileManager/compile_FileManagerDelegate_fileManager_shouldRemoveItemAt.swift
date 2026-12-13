// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

private final class Del: NSObject, FileManagerDelegate {
    func fileManager(_ a0: FileManager, shouldRemoveItemAt a1: URL) -> Bool { true }
}

func probe_Foundation_FileManager_compile_FileManagerDelegate_fileManager_shouldRemoveItemAt(_ r: Recorder) {
    let d = Del()
    let f: (FileManager, URL) -> Bool = d.fileManager(_:shouldRemoveItemAt:)
    _ = f
    r.record("compiled", true)
}
