// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_DirectoryEnumerator_directoryAttributes(_ r: Recorder) {
    let p: KeyPath<FileManager.DirectoryEnumerator, [FileAttributeKey: Any]?> = \FileManager.DirectoryEnumerator.directoryAttributes
    _ = p
    r.record("compiled", true)
}
