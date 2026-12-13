// SPDX-License-Identifier: Apache-2.0
// Compile probe of FileWrapper: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_FileWrapper(_ r: Recorder) {
    let type: AnyObject.Type = FileWrapper.self
    _ = type
    r.record("compiled", true)
}
