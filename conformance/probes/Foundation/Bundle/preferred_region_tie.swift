// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_preferred_region_tie(_ r: Recorder) {
    let available = ["en-GB", "en-NZ"]
    let preferences = ["en-AU"]
    r.record("forward", Bundle.preferredLocalizations(from: available, forPreferences: preferences))
    r.record("reversed", Bundle.preferredLocalizations(from: Array(available.reversed()), forPreferences: preferences))
}
