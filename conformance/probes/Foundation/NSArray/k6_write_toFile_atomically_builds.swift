// SPDX-License-Identifier: Apache-2.0
// K6: whether write(toFile:atomically:), deprecated in 27.3, builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k6_write_toFile_atomically_builds(_ r: Recorder) {
    let f: (NSArray, String) -> Bool = { $0.write(toFile: $1, atomically: true) }
    _ = f
    r.record("compiled", true)
}
