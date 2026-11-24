// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_emoji_extend_two(_ r: Recorder) {
    r.record("value", "\u{1F680}\u{1F680}".padding(toLength: 6, withPad: "+", startingAt: 0))
}
