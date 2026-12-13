// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_enumerator_at_includingPropertiesForKeys_options_errorHandler(_ r: Recorder) {
    let f: (FileManager) -> (URL, [URLResourceKey]?, FileManager.DirectoryEnumerationOptions, ((URL, Error) -> Bool)?) -> FileManager.DirectoryEnumerator? = FileManager.enumerator(at:includingPropertiesForKeys:options:errorHandler:)
    _ = f
    r.record("compiled", true)
}
