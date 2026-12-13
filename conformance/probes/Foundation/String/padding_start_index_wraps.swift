// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_padding_start_index_wraps(_ r: Recorder) {
    r.record("wrapOne", "z".padding(toLength: 6, withPad: "xyz", startingAt: 1))
    r.record("wrapEnd", "z".padding(toLength: 6, withPad: "xyz", startingAt: 2))
    r.record("noPadNeeded", "zz".padding(toLength: 2, withPad: "xyz", startingAt: 1))
}
