// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_DirectoryEnumerationOptions_init_rawValue(_ r: Recorder) {
    let o = FileManager.DirectoryEnumerationOptions(rawValue: 1)
    _ = o
    r.record("compiled", true)
}
