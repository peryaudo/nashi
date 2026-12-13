// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zeroBehavior_raw_values(_ r: Recorder) {
    r.record("default", DateComponentsFormatter.ZeroFormattingBehavior.`default`.rawValue)
    r.record("dropLeading", DateComponentsFormatter.ZeroFormattingBehavior.dropLeading.rawValue)
    r.record("dropMiddle", DateComponentsFormatter.ZeroFormattingBehavior.dropMiddle.rawValue)
    r.record("dropTrailing", DateComponentsFormatter.ZeroFormattingBehavior.dropTrailing.rawValue)
    r.record("dropAll", DateComponentsFormatter.ZeroFormattingBehavior.dropAll.rawValue)
    r.record("pad", DateComponentsFormatter.ZeroFormattingBehavior.pad.rawValue)
    let empty: DateComponentsFormatter.ZeroFormattingBehavior = []
    r.record("empty", empty.rawValue)
}
