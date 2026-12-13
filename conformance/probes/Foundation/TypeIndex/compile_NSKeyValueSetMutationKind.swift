// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueSetMutationKind: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueSetMutationKind(_ r: Recorder) {
    let type: Any.Type = NSKeyValueSetMutationKind.self
    _ = type
    r.record("compiled", true)
}
