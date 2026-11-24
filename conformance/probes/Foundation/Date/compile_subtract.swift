// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_subtract(_ r: Recorder) {
    let subtract: (Date, TimeInterval) -> Date = (-)
    _ = subtract
    r.record("compiled", true)
}
