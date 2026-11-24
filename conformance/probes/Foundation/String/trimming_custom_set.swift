// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_custom_set(_ r: Recorder) {
    r.record("value", "xyhixyhiyx".trimmingCharacters(in: CharacterSet(charactersIn: "xy")))
}
