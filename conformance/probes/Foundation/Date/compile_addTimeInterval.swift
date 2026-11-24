// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_addTimeInterval(_ r: Recorder) {
    var date = Date(timeIntervalSinceReferenceDate: 0)
    let nothing: Void = date.addTimeInterval(TimeInterval(1))
    _ = nothing
    r.record("compiled", true)
}
