// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_distance(_ r: Recorder) {
    let distance: (Date) -> (Date) -> TimeInterval = Date.distance(to:)
    _ = distance
    r.record("compiled", true)
}
