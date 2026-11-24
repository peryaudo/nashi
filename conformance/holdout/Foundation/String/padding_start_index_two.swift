// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_start_index_two(_ r: Recorder) {
    r.record("value", "q".padding(toLength: 8, withPad: "abc", startingAt: 2))
}
