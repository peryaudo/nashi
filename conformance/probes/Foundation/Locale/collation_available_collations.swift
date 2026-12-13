// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_collation_available_collations(_ r: Recorder) {
    r.record("list", Locale.Collation.availableCollations.map { $0.identifier })
}
