// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_DirectoryEnumerator_level(_ r: Recorder) {
    let p: KeyPath<FileManager.DirectoryEnumerator, Int> = \FileManager.DirectoryEnumerator.level
    _ = p
    r.record("compiled", true)
}
