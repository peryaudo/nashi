// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_type_ZeroFormattingBehavior(_ r: Recorder) {
    let type: DateComponentsFormatter.ZeroFormattingBehavior.Type = DateComponentsFormatter.ZeroFormattingBehavior.self
    _ = type
    r.record("compiled", true)
}
