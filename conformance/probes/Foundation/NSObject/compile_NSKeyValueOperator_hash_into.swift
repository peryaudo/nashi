// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueOperator.hash(into:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSKeyValueOperator_hash_into(_ r: Recorder) {
    let f: (NSKeyValueOperator, inout Hasher) -> Void = { $0.hash(into: &$1) }
    _ = f
    r.record("compiled", true)
}
