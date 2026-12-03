// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_QualityOfService_init_rawValue_other(_ r: Recorder) {
    let f: (Int) -> QualityOfService? = { QualityOfService(rawValue: $0) }
    _ = f
    r.record("compiled", true)
}
