// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_changeCurrentDirectoryPath(_ r: Recorder) {
    let f: (FileManager) -> (String) -> Bool = FileManager.changeCurrentDirectoryPath(_:)
    _ = f
    r.record("compiled", true)
}
