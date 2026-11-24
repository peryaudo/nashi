// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_init_PadPosition_rawValue(_ r: Recorder) {
    let make: (UInt) -> NumberFormatter.PadPosition? = NumberFormatter.PadPosition.init(rawValue:)
    _ = make
    r.record("compiled", true)
}
