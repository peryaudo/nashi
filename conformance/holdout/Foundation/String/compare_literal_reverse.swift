// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_literal_reverse(_ r: Recorder) {
    r.record("standard", "u\u{308}".compare("\u{FC}").rawValue)
    r.record("literal", "u\u{308}".compare("\u{FC}", options: .literal).rawValue)
}
