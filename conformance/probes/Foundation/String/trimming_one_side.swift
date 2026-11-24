// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_one_side(_ r: Recorder) {
    r.record("leading", "xxhi".trimmingCharacters(in: CharacterSet(charactersIn: "x")))
    r.record("trailing", "hixx".trimmingCharacters(in: CharacterSet(charactersIn: "x")))
}
