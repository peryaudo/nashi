// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueSetMutationKind.set: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueSetMutationKind_set(_ r: Recorder) {
    let f: NSKeyValueSetMutationKind = NSKeyValueSetMutationKind.set
    _ = f
    r.record("compiled", true)
}
