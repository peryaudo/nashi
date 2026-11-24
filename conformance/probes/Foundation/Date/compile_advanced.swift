// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_advanced(_ r: Recorder) {
    let advanced: (Date) -> (TimeInterval) -> Date = Date.advanced(by:)
    _ = advanced
    r.record("compiled", true)
}
