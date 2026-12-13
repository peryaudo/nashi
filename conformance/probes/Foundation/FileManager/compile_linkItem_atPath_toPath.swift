// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_linkItem_atPath_toPath(_ r: Recorder) {
    let f: (FileManager) -> (String, String) throws -> Void = FileManager.linkItem(atPath:toPath:)
    _ = f
    r.record("compiled", true)
}
