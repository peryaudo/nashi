// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_URL_resourceValues_forKeys(_ r: Recorder) {
    let f: (URL, Set<URLResourceKey>) throws -> URLResourceValues = { url, keys in try url.resourceValues(forKeys: keys) }
    _ = f
    r.record("compiled", true)
}
