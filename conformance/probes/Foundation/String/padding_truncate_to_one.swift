// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_truncate_to_one(_ r: Recorder) {
    r.record("value", "xyz".padding(toLength: 1, withPad: "0", startingAt: 0))
}
