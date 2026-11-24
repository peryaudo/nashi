// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_invalid_pattern(_ r: Recorder) {
    r.record("value", "a(b".replacingOccurrences(of: "(", with: "-", options: .regularExpression))
}
