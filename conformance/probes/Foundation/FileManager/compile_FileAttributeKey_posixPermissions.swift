// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_FileAttributeKey_posixPermissions(_ r: Recorder) {
    let v: FileAttributeKey = .posixPermissions
    _ = v
    r.record("compiled", true)
}
