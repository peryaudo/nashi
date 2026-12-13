// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unit_init_coder(_ r: Recorder) {
    let make: (NSCoder) -> Unit? = Unit.init(coder:)
    _ = make
    r.record("compiled", true)
}
