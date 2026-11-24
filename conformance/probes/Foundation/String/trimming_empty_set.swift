// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_empty_set(_ r: Recorder) {
    r.record("value", " keep ".trimmingCharacters(in: CharacterSet()))
}
