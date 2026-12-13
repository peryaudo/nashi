// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_FileManagerDelegate_fileManager_shouldLinkItemAt_to(_ r: Recorder) {
    let f: (any FileManagerDelegate) -> (FileManager, URL, URL) -> Bool = FileManagerDelegate.fileManager(_:shouldLinkItemAt:to:)
    _ = f
    r.record("compiled", true)
}
