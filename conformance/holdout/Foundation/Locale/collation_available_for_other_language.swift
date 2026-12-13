// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_collation_available_for_other_language(_ r: Recorder) {
    r.record("list", ["de", "sv", "es", "ja"].map { Locale.Collation.availableCollations(for: Locale.Language(identifier: $0)).map { $0.identifier } })
}
