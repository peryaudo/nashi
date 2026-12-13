// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiverDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyedUnarchiverDelegate(_ r: Recorder) {
    let type: Any.Type = (any NSKeyedUnarchiverDelegate).self
    _ = type
    r.record("compiled", true)
}
