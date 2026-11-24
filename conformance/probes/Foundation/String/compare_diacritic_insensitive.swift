// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_diacritic_insensitive(_ r: Recorder) {
    r.record("standard", "r\u{E9}sum\u{E9}".compare("resume").rawValue)
    r.record("insensitive", "r\u{E9}sum\u{E9}".compare("resume", options: .diacriticInsensitive).rawValue)
}
