// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zeroBehavior_getter_keeps_assigned(_ r: Recorder) {
    let f = DateComponentsFormatter()
    f.zeroFormattingBehavior = []
    r.record("empty", f.zeroFormattingBehavior.rawValue)
    f.zeroFormattingBehavior = [.dropLeading, .dropTrailing]
    r.record("leadingTrailing", f.zeroFormattingBehavior.rawValue)
    f.zeroFormattingBehavior = [.`default`, .dropAll]
    r.record("defaultDropAll", f.zeroFormattingBehavior.rawValue)
    f.zeroFormattingBehavior = .pad
    r.record("pad", f.zeroFormattingBehavior.rawValue)
}
