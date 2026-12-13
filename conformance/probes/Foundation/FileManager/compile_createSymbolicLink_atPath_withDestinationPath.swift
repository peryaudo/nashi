// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_createSymbolicLink_atPath_withDestinationPath(_ r: Recorder) {
    let f: (FileManager) -> (String, String) throws -> Void = FileManager.createSymbolicLink(atPath:withDestinationPath:)
    _ = f
    r.record("compiled", true)
}
