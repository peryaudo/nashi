// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacingCharacters_full_range(_ r: Recorder) {
    let text = "abcd"
    r.record("value", text.replacingCharacters(in: text.startIndex..<text.endIndex, with: "z"))
}
