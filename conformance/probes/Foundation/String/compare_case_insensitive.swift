// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_case_insensitive(_ r: Recorder) {
    r.record("value", "Straw".compare("sTRAW", options: .caseInsensitive).rawValue)
    r.record("different", "straw".compare("STRAY", options: .caseInsensitive).rawValue)
}
