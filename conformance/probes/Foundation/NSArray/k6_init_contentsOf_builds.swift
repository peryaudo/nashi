// SPDX-License-Identifier: Apache-2.0
// K6: whether NSArray(contentsOf:), deprecated in 27.3, builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k6_init_contentsOf_builds(_ r: Recorder) {
    let f: (URL) -> NSArray? = { NSArray(contentsOf: $0) }
    _ = f
    r.record("compiled", true)
}
