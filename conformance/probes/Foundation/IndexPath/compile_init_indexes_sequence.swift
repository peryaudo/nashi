// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.init(indexes:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_init_indexes_sequence(_ r: Recorder) {
    let p = IndexPath(indexes: 1...2)
    _ = p
    r.record("compiles", true)
}
