// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_available_identifiers_full(_ r: Recorder) {
    r.record("all", NSLocale.availableLocaleIdentifiers)
}
