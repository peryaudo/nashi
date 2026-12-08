// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_Formatter_Context_init_rawValue(_ r: Recorder) {
    let make: (Int) -> Formatter.Context? = Formatter.Context.init(rawValue:)
    _ = make
    r.record("compiled", true)
}
