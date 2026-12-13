// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_createSymbolicLink_at_withDestinationURL(_ r: Recorder) {
    let f: (FileManager) -> (URL, URL) throws -> Void = FileManager.createSymbolicLink(at:withDestinationURL:)
    _ = f
    r.record("compiled", true)
}
