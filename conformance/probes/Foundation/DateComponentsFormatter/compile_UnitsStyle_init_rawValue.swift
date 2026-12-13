// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_UnitsStyle_init_rawValue(_ r: Recorder) {
    let make: (Int) -> DateComponentsFormatter.UnitsStyle? = DateComponentsFormatter.UnitsStyle.init(rawValue:)
    _ = make
    r.record("compiled", true)
}
