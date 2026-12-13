// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zeroBehavior_bit_operations(_ r: Recorder) {
    r.record("intersection", DateComponentsFormatter.ZeroFormattingBehavior.dropAll.intersection(.dropLeading).rawValue)
    r.record("subtracting", DateComponentsFormatter.ZeroFormattingBehavior.dropAll.subtracting(.dropMiddle).rawValue)
    let f = DateComponentsFormatter()
    f.zeroFormattingBehavior = DateComponentsFormatter.ZeroFormattingBehavior(rawValue: 1 << 21)
    r.record("unnamed", f.zeroFormattingBehavior.rawValue)
}
