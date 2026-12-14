// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_key_custom_raw_value(_ r: Recorder) {
    r.record("rawValues", ["", "Example.LocaleKey"].map { NSLocale.Key(rawValue: $0).rawValue })
}
