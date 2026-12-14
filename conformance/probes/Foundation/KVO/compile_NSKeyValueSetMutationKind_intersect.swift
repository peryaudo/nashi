// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueSetMutationKind.intersect: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueSetMutationKind_intersect(_ r: Recorder) {
    let f: NSKeyValueSetMutationKind = NSKeyValueSetMutationKind.intersect
    _ = f
    r.record("compiled", true)
}
