// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

private final class Del: NSObject, FileManagerDelegate {
    func fileManager(_ a0: FileManager, shouldRemoveItemAtPath a1: String) -> Bool { true }
}

func probe_Foundation_FileManager_compile_FileManagerDelegate_fileManager_shouldRemoveItemAtPath(_ r: Recorder) {
    let d = Del()
    let f: (FileManager, String) -> Bool = d.fileManager(_:shouldRemoveItemAtPath:)
    _ = f
    r.record("compiled", true)
}
