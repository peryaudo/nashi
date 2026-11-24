// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_extend_dots(_ r: Recorder) {
    r.record("value", "Name".padding(toLength: 10, withPad: ".", startingAt: 0))
}
