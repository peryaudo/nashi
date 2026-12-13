// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_DirectoryEnumerator_skipDescendents(_ r: Recorder) {
    let f: (FileManager.DirectoryEnumerator) -> () -> Void = FileManager.DirectoryEnumerator.skipDescendents
    _ = f
    r.record("compiled", true)
}
