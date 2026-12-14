// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_region_order(_ r: Recorder) {
    let available = ["es-AR", "es-CL"]
    let preferences = ["es-UY"]
    r.record("forward", Bundle.preferredLocalizations(from: available, forPreferences: preferences))
    r.record("reversed", Bundle.preferredLocalizations(from: Array(available.reversed()), forPreferences: preferences))
}
