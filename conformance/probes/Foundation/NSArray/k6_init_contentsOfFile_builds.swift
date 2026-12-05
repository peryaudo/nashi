// SPDX-License-Identifier: Apache-2.0
// K6: whether NSArray(contentsOfFile:), deprecated in 27.3, builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k6_init_contentsOfFile_builds(_ r: Recorder) {
    let f: (String) -> NSArray? = { NSArray(contentsOfFile: $0) }
    _ = f
    r.record("compiled", true)
}
