// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zeroBehavior_set_algebra(_ r: Recorder) {
    let three: DateComponentsFormatter.ZeroFormattingBehavior = [.dropLeading, .dropMiddle, .dropTrailing]
    r.record("dropAllIsUnion", three == .dropAll)
    r.record("dropAllContainsLeading", DateComponentsFormatter.ZeroFormattingBehavior.dropAll.contains(.dropLeading))
    r.record("dropAllContainsPad", DateComponentsFormatter.ZeroFormattingBehavior.dropAll.contains(.pad))
    r.record("padContainsDefault", DateComponentsFormatter.ZeroFormattingBehavior.pad.contains(.`default`))
    r.record("unionRaw", DateComponentsFormatter.ZeroFormattingBehavior.dropLeading.union(.pad).rawValue)
    r.record("initIsEmpty", DateComponentsFormatter.ZeroFormattingBehavior().isEmpty)
    r.record("initRaw", DateComponentsFormatter.ZeroFormattingBehavior().rawValue)
}
