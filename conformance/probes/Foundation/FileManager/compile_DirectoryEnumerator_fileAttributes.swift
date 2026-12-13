// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_DirectoryEnumerator_fileAttributes(_ r: Recorder) {
    let p: KeyPath<FileManager.DirectoryEnumerator, [FileAttributeKey: Any]?> = \FileManager.DirectoryEnumerator.fileAttributes
    _ = p
    r.record("compiled", true)
}
