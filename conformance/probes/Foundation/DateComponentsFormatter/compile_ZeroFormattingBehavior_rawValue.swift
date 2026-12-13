// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_ZeroFormattingBehavior_rawValue(_ r: Recorder) {
    let raw: (DateComponentsFormatter.ZeroFormattingBehavior) -> UInt = { $0.rawValue }
    _ = raw
    r.record("compiled", true)
}
