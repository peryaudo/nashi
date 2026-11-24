// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_add_unit(_ r: Recorder) {
    let add: (Measurement<Unit>, Measurement<Unit>) -> Measurement<Unit> = (+)
    _ = add
    r.record("compiled", true)
}
