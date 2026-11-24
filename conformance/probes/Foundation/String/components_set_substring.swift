// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_set_substring(_ r: Recorder) {
    let slice = "skip:a-b_c".dropFirst(5)
    r.record("parts", slice.components(separatedBy: CharacterSet(charactersIn: "-_")))
}
