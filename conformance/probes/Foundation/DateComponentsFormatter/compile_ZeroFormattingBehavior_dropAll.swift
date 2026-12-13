// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_ZeroFormattingBehavior_dropAll(_ r: Recorder) {
    let value: DateComponentsFormatter.ZeroFormattingBehavior = DateComponentsFormatter.ZeroFormattingBehavior.dropAll
    _ = value
    r.record("compiled", true)
}
