// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_multiple_words(_ r: Recorder) {
    r.record("value", "the cat and the hat".replacingOccurrences(of: "the", with: "a"))
}
