// SPDX-License-Identifier: Apache-2.0
// K2: whether NSMutableArray(contentsOfFile:) builds, the initializer of NSArray being inherited.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k2_mutable_contentsOfFile_builds(_ r: Recorder) {
    let f: (String) -> NSMutableArray? = { NSMutableArray(contentsOfFile: $0) }
    _ = f
    r.record("compiled", true)
}
