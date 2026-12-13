// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_DirectoryEnumerationOptions_skipsHiddenFiles(_ r: Recorder) {
    let v: FileManager.DirectoryEnumerationOptions = .skipsHiddenFiles
    _ = v
    r.record("compiled", true)
}
