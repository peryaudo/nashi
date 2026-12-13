// SPDX-License-Identifier: Apache-2.0
// Compile probe of IndexPath: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_IndexPath(_ r: Recorder) {
    let type: Any.Type = IndexPath.self
    _ = type
    r.record("compiled", true)
}
