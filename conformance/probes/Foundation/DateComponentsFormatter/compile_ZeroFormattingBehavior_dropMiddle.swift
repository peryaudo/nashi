// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_ZeroFormattingBehavior_dropMiddle(_ r: Recorder) {
    let value: DateComponentsFormatter.ZeroFormattingBehavior = DateComponentsFormatter.ZeroFormattingBehavior.dropMiddle
    _ = value
    r.record("compiled", true)
}
