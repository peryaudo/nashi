// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_lookbehind(_ r: Recorder) {
    r.record("value", "ab cb".replacingOccurrences(of: "(?<=a)b", with: "X", options: .regularExpression))
}
