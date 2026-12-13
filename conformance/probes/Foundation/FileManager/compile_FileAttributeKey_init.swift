// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_FileAttributeKey_init(_ r: Recorder) {
    let k = FileAttributeKey("x")
    _ = k
    r.record("compiled", true)
}
