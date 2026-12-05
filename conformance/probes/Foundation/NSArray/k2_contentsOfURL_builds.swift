// SPDX-License-Identifier: Apache-2.0
// K2: whether NSArray(contentsOfURL:) builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k2_contentsOfURL_builds(_ r: Recorder) {
    let f: (URL) -> NSArray? = { NSArray(contentsOfURL: $0) }
    _ = f
    r.record("compiled", true)
}
