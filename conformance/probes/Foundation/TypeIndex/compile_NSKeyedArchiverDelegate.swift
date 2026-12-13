// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiverDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyedArchiverDelegate(_ r: Recorder) {
    let type: Any.Type = (any NSKeyedArchiverDelegate).self
    _ = type
    r.record("compiled", true)
}
