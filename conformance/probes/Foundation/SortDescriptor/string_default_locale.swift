// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_string_default_locale(_ r: Recorder) {
    r.record("lexical_nil", String.Comparator(.lexical).locale == nil)
    r.record("localized_matches_current", String.Comparator(.localized).locale == Locale.current)
    r.record("options_matches_current", String.Comparator(options: []).locale == Locale.current)
    r.record("standard_options", Int(String.Comparator(.localizedStandard).options.rawValue))
}
