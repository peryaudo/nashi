// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_contentsEqual_atPath_andPath(_ r: Recorder) {
    let f: (FileManager) -> (String, String) -> Bool = FileManager.contentsEqual(atPath:andPath:)
    _ = f
    r.record("compiled", true)
}
