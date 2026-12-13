// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_DirectoryEnumerationOptions_skipsSubdirectoryDescendants(_ r: Recorder) {
    let v: FileManager.DirectoryEnumerationOptions = .skipsSubdirectoryDescendants
    _ = v
    r.record("compiled", true)
}
