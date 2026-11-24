// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex(_ r: Recorder) {
    r.record("value", "a1b22c333".replacingOccurrences(of: "[0-9]+", with: "#", options: .regularExpression))
}
