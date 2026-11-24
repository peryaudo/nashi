// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_anchored(_ r: Recorder) {
    r.record("value", "abab".replacingOccurrences(of: "ab", with: "X", options: .anchored))
    r.record("noMatchAtStart", "cabab".replacingOccurrences(of: "ab", with: "X", options: .anchored))
}
