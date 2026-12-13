// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_available_identifiers_sorted(_ r: Recorder) {
    let ids = NSLocale.availableLocaleIdentifiers
    r.record("count", ids.count)
    r.record("sorted", ids.sorted())
}
