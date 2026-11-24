// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_punctuation(_ r: Recorder) {
    r.record("value", "...hi, there!?".trimmingCharacters(in: .punctuationCharacters))
}
