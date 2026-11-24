// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_literal(_ r: Recorder) {
    r.record("standard", "\u{E9}".compare("e\u{301}").rawValue)
    r.record("literal", "\u{E9}".compare("e\u{301}", options: .literal).rawValue)
}
