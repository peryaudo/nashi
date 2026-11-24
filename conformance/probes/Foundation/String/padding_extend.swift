// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_extend(_ r: Recorder) {
    r.record("value", "abc".padding(toLength: 8, withPad: "-", startingAt: 0))
}
