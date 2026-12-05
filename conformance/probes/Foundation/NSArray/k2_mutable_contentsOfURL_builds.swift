// SPDX-License-Identifier: Apache-2.0
// K2: whether NSMutableArray(contentsOfURL:) builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k2_mutable_contentsOfURL_builds(_ r: Recorder) {
    let f: (URL) -> NSMutableArray? = { NSMutableArray(contentsOfURL: $0) }
    _ = f
    r.record("compiled", true)
}
