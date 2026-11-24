// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_compare(_ r: Recorder) {
    let compare: (Date) -> (Date) -> ComparisonResult = Date.compare(_:)
    _ = compare
    r.record("compiled", true)
}
