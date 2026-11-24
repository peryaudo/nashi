// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_password_set(_ r: Recorder) {
    r.record("value", "s:e@c/r?t#1".addingPercentEncoding(withAllowedCharacters: .urlPasswordAllowed))
}
