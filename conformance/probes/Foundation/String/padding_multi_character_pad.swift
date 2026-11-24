// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_multi_character_pad(_ r: Recorder) {
    r.record("value", "ab".padding(toLength: 7, withPad: "xyz", startingAt: 0))
    r.record("lastIndex", "ab".padding(toLength: 7, withPad: "xyz", startingAt: 2))
}
