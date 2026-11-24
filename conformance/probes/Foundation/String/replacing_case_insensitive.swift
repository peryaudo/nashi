// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_case_insensitive(_ r: Recorder) {
    r.record("sensitive", "Cat cat CAT".replacingOccurrences(of: "cat", with: "dog"))
    r.record("insensitive", "Cat cat CAT".replacingOccurrences(of: "cat", with: "dog", options: .caseInsensitive))
}
