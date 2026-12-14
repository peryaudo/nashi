// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueSetMutationKind.union: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueSetMutationKind_union(_ r: Recorder) {
    let f: NSKeyValueSetMutationKind = NSKeyValueSetMutationKind.union
    _ = f
    r.record("compiled", true)
}
