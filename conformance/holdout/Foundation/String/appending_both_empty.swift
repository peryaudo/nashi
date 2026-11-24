// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_appending_both_empty(_ r: Recorder) {
    let joined = "".appending("")
    r.record("value", joined)
    r.record("isEmpty", joined.isEmpty)
}
