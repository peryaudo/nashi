// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_isDeletableFile_atPath(_ r: Recorder) {
    let f: (FileManager) -> (String) -> Bool = FileManager.isDeletableFile(atPath:)
    _ = f
    r.record("compiled", true)
}
