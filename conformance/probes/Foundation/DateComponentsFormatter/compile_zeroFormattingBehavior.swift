// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_zeroFormattingBehavior(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateComponentsFormatter, DateComponentsFormatter.ZeroFormattingBehavior> = \DateComponentsFormatter.zeroFormattingBehavior
    _ = path
    r.record("compiled", true)
}
