// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_start_index(_ r: Recorder) {
    r.record("value", "abc".padding(toLength: 9, withPad: "12", startingAt: 1))
}
