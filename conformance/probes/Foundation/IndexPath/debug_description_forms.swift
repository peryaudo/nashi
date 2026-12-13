// SPDX-License-Identifier: Apache-2.0
// debugDescription of paths.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_debug_description_forms(_ r: Recorder) {
    let ps: [IndexPath] = [[], [5], [1, 2], [1, 2, 3], [-1, Int.max]]
    r.record("debugDescription", ps.map { $0.debugDescription })
}
