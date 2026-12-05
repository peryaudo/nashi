// SPDX-License-Identifier: Apache-2.0
// K2: whether NSArray(contentsOfURL:error:) builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k2_contentsOfURL_error_builds(_ r: Recorder) {
    let f: (URL) throws -> NSArray = { try NSArray(contentsOfURL: $0, error: ()) }
    _ = f
    r.record("compiled", true)
}
