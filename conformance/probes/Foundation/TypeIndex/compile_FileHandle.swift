// SPDX-License-Identifier: Apache-2.0
// Compile probe of FileHandle: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_FileHandle(_ r: Recorder) {
    let type: AnyObject.Type = FileHandle.self
    _ = type
    r.record("compiled", true)
}
