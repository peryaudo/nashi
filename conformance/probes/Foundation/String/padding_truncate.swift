// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_truncate(_ r: Recorder) {
    r.record("value", "abcdef".padding(toLength: 4, withPad: "-", startingAt: 0))
}
