// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_collation_available_for_language(_ r: Recorder) {
    r.record("list", Locale.Collation.availableCollations(for: Locale.Language(identifier: "zh")).map { $0.identifier })
}
