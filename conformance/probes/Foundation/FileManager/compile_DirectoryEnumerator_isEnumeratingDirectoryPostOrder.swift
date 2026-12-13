// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_DirectoryEnumerator_isEnumeratingDirectoryPostOrder(_ r: Recorder) {
    let p: KeyPath<FileManager.DirectoryEnumerator, Bool> = \FileManager.DirectoryEnumerator.isEnumeratingDirectoryPostOrder
    _ = p
    r.record("compiled", true)
}
