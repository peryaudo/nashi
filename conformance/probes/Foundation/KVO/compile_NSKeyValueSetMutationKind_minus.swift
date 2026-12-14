// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueSetMutationKind.minus: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueSetMutationKind_minus(_ r: Recorder) {
    let f: NSKeyValueSetMutationKind = NSKeyValueSetMutationKind.minus
    _ = f
    r.record("compiled", true)
}
