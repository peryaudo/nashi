// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_greater_or_equal(_ r: Recorder) {
    let greaterOrEqual: (Date, Date) -> Bool = (>=)
    _ = greaterOrEqual
    r.record("compiled", true)
}
