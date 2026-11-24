// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_subtract_assign(_ r: Recorder) {
    let subtractAssign: (inout Date, TimeInterval) -> Void = (-=)
    _ = subtractAssign
    r.record("compiled", true)
}
