// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_all_custom(_ r: Recorder) {
    r.record("value", "abcabc".trimmingCharacters(in: CharacterSet(charactersIn: "abc")))
}
