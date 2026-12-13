// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_contentsOfDirectory_at_includingPropertiesForKeys_options(_ r: Recorder) {
    let f: (FileManager) -> (URL, [URLResourceKey]?, FileManager.DirectoryEnumerationOptions) throws -> [URL] = FileManager.contentsOfDirectory(at:includingPropertiesForKeys:options:)
    _ = f
    r.record("compiled", true)
}
