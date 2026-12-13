// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zeroBehavior_getter_other(_ r: Recorder) {
    let f = DateComponentsFormatter()
    f.zeroFormattingBehavior = [.dropMiddle, .pad]
    r.record("middlePad", f.zeroFormattingBehavior.rawValue)
    f.zeroFormattingBehavior = DateComponentsFormatter.ZeroFormattingBehavior(rawValue: 1 << 20)
    r.record("unnamed", f.zeroFormattingBehavior.rawValue)
}
