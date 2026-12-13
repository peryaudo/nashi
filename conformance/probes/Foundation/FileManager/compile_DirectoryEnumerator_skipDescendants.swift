// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_DirectoryEnumerator_skipDescendants(_ r: Recorder) {
    let f: (FileManager.DirectoryEnumerator) -> () -> Void = FileManager.DirectoryEnumerator.skipDescendants
    _ = f
    r.record("compiled", true)
}
