// SPDX-License-Identifier: Apache-2.0
// Compile probe of FileManager: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_FileManager(_ r: Recorder) {
    let type: AnyObject.Type = FileManager.self
    _ = type
    r.record("compiled", true)
}
