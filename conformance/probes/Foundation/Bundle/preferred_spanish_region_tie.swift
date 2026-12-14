// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_spanish_region_tie(_ r: Recorder) {
    let available = ["es-PE", "es-CO"]
    let preferences = ["es-EC"]
    r.record("forward", Bundle.preferredLocalizations(from: available, forPreferences: preferences))
    r.record("reversed", Bundle.preferredLocalizations(
        from: Array(available.reversed()), forPreferences: preferences))
}
