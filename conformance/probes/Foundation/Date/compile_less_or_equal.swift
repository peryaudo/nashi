// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_less_or_equal(_ r: Recorder) {
    let lessOrEqual: (Date, Date) -> Bool = (<=)
    _ = lessOrEqual
    r.record("compiled", true)
}
