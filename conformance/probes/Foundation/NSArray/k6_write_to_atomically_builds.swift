// SPDX-License-Identifier: Apache-2.0
// K6: whether write(to:atomically:), deprecated in 27.3, builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k6_write_to_atomically_builds(_ r: Recorder) {
    let f: (NSArray, URL) -> Bool = { $0.write(to: $1, atomically: true) }
    _ = f
    r.record("compiled", true)
}
