// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_template_literal_without_regex(_ r: Recorder) {
    r.record("value", "abc".replacingOccurrences(of: "b", with: "$0\\1"))
}
