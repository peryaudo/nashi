// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_language_code_iso_language_codes(_ r: Recorder) {
    r.record("list", Locale.LanguageCode.isoLanguageCodes.map { $0.identifier })
}
