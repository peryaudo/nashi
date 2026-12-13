// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zeroBehavior_init_rawValue_other(_ r: Recorder) {
    r.record("high", DateComponentsFormatter.ZeroFormattingBehavior(rawValue: 1 << 40).rawValue)
    r.record("five", DateComponentsFormatter.ZeroFormattingBehavior(rawValue: 5).rawValue)
    r.record("fiveContainsLeading", DateComponentsFormatter.ZeroFormattingBehavior(rawValue: 5).contains(.dropLeading))
    r.record("intersection", DateComponentsFormatter.ZeroFormattingBehavior.dropAll.intersection(.dropMiddle).rawValue)
    r.record("subtracting", DateComponentsFormatter.ZeroFormattingBehavior.dropAll.subtracting(.dropTrailing).rawValue)
}
