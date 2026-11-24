// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_empty_receiver(_ r: Recorder) {
    r.record("value", "".padding(toLength: 3, withPad: "ab", startingAt: 0))
}
