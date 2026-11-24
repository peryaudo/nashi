// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_case_insensitive_mixed(_ r: Recorder) {
    r.record("value", "Yes yES no".replacingOccurrences(of: "YES", with: "ok", options: .caseInsensitive))
}
