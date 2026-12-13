// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_removeItem_at(_ r: Recorder) {
    let f: (FileManager) -> (URL) throws -> Void = FileManager.removeItem(at:)
    _ = f
    r.record("compiled", true)
}
