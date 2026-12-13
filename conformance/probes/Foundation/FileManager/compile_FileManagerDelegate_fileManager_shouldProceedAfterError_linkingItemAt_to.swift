// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_FileManagerDelegate_fileManager_shouldProceedAfterError_linkingItemAt_to(_ r: Recorder) {
    let f: (any FileManagerDelegate) -> (FileManager, Error, URL, URL) -> Bool = FileManagerDelegate.fileManager(_:shouldProceedAfterError:linkingItemAt:to:)
    _ = f
    r.record("compiled", true)
}
