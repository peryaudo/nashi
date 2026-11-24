// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_case_PadPosition_beforePrefix(_ r: Recorder) {
    let value: NumberFormatter.PadPosition = .beforePrefix
    _ = value
    r.record("compiled", true)
}
