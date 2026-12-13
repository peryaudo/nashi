// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_ZeroFormattingBehavior_init_rawValue(_ r: Recorder) {
    let make: (UInt) -> DateComponentsFormatter.ZeroFormattingBehavior = DateComponentsFormatter.ZeroFormattingBehavior.init(rawValue:)
    _ = make
    r.record("compiled", true)
}
