// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

private final class Del: NSObject, FileManagerDelegate {
    func fileManager(_ a0: FileManager, shouldMoveItemAtPath a1: String, toPath a2: String) -> Bool { true }
}

func probe_Foundation_FileManager_compile_FileManagerDelegate_fileManager_shouldMoveItemAtPath_toPath(_ r: Recorder) {
    let d = Del()
    let f: (FileManager, String, String) -> Bool = d.fileManager(_:shouldMoveItemAtPath:toPath:)
    _ = f
    r.record("compiled", true)
}
