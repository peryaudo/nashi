// SPDX-License-Identifier: Apache-2.0
// Compile probe of FileManagerDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_FileManagerDelegate(_ r: Recorder) {
    let type: Any.Type = (any FileManagerDelegate).self
    _ = type
    r.record("compiled", true)
}
