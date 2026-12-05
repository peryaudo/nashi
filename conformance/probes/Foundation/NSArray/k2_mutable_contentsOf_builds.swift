// SPDX-License-Identifier: Apache-2.0
// K2: whether NSMutableArray(contentsOf:) builds, the initializer of NSArray being inherited.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k2_mutable_contentsOf_builds(_ r: Recorder) {
    let f: (URL) -> NSMutableArray? = { NSMutableArray(contentsOf: $0) }
    _ = f
    r.record("compiled", true)
}
