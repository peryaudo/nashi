// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_case_PadPosition_afterSuffix(_ r: Recorder) {
    let value: NumberFormatter.PadPosition = .afterSuffix
    _ = value
    r.record("compiled", true)
}
