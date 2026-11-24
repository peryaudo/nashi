// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_init_Style_rawValue(_ r: Recorder) {
    let make: (UInt) -> NumberFormatter.Style? = NumberFormatter.Style.init(rawValue:)
    _ = make
    r.record("compiled", true)
}
