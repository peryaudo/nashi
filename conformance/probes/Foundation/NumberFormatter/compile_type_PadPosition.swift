// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_type_PadPosition(_ r: Recorder) {
    let type: NumberFormatter.PadPosition.Type = NumberFormatter.PadPosition.self
    _ = type
    r.record("compiled", true)
}
