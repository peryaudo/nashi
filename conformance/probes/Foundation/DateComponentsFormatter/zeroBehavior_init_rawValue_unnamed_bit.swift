// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_zeroBehavior_init_rawValue_unnamed_bit(_ r: Recorder) {
    let value = DateComponentsFormatter.ZeroFormattingBehavior(rawValue: 1 << 20)
    r.record("raw", value.rawValue)
    r.record("isEmpty", value.isEmpty)
}
