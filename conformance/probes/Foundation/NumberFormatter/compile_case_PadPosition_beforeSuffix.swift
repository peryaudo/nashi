// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_case_PadPosition_beforeSuffix(_ r: Recorder) {
    let value: NumberFormatter.PadPosition = .beforeSuffix
    _ = value
    r.record("compiled", true)
}
