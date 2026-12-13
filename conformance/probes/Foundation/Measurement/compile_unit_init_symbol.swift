// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unit_init_symbol(_ r: Recorder) {
    let make: (String) -> Unit = Unit.init(symbol:)
    _ = make
    r.record("compiled", true)
}
