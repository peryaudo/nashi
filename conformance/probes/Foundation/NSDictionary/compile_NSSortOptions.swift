// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSortOptions: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSSortOptions(_ r: Recorder) {
    let t: NSSortOptions.Type = NSSortOptions.self
    let value: NSSortOptions = []
    _ = (t, value)
    r.record("compiled", true)
}
