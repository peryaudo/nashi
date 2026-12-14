// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueSetMutationKind.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueSetMutationKind_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSKeyValueSetMutationKind? = { NSKeyValueSetMutationKind(rawValue: $0) }
    _ = f
    r.record("compiled", true)
}
