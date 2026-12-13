// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_ZeroFormattingBehavior_default(_ r: Recorder) {
    let value: DateComponentsFormatter.ZeroFormattingBehavior = DateComponentsFormatter.ZeroFormattingBehavior.`default`
    _ = value
    r.record("compiled", true)
}
