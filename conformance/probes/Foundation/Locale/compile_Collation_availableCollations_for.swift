// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Collation_availableCollations_for(_ r: Recorder) {
    let f0: (Locale.Language) -> [Locale.Collation] = Locale.Collation.availableCollations(for:); _ = f0
    r.record("compiled", true)
}
