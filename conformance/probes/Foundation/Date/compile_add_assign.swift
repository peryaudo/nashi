// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_add_assign(_ r: Recorder) {
    let addAssign: (inout Date, TimeInterval) -> Void = (+=)
    _ = addAssign
    r.record("compiled", true)
}
