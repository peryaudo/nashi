// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.hash(into:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_hash_into(_ r: Recorder) {
    let f: (NSObject, inout Hasher) -> Void = { $0.hash(into: &$1) }
    _ = f
    r.record("compiled", true)
}
