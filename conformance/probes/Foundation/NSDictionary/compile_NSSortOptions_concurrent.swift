// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSortOptions.concurrent: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSSortOptions_concurrent(_ r: Recorder) {
    let f: NSSortOptions = NSSortOptions.concurrent
    _ = f
    r.record("compiled", true)
}
