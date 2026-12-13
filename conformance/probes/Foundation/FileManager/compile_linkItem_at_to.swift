// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_linkItem_at_to(_ r: Recorder) {
    let f: (FileManager) -> (URL, URL) throws -> Void = FileManager.linkItem(at:to:)
    _ = f
    r.record("compiled", true)
}
