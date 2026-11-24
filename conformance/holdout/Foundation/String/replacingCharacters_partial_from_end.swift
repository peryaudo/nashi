// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_partial_from_end(_ r: Recorder) {
    let text = "abc"
    r.record("value", text.replacingCharacters(in: text.endIndex..., with: "!"))
}
