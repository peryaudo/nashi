// SPDX-License-Identifier: Apache-2.0
// K2: whether NSDictionary(contentsOfURL:error:) builds (compiled, never run).
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_k2_contentsOfURL_error_builds(_ r: Recorder) {
    let f: (URL) throws -> NSDictionary = { try NSDictionary(contentsOfURL: $0, error: ()) }
    _ = f
    r.record("compiled", true)
}
