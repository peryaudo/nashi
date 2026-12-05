// SPDX-License-Identifier: Apache-2.0
// K2: whether NSArray(contentsOf:error:) builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k2_contentsOf_error_builds(_ r: Recorder) {
    let f: (URL) throws -> NSArray = { try NSArray(contentsOf: $0, error: ()) }
    _ = f
    r.record("compiled", true)
}
