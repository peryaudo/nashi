// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSortOptions.stable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSSortOptions_stable(_ r: Recorder) {
    let f: NSSortOptions = NSSortOptions.stable
    _ = f
    r.record("compiled", true)
}
