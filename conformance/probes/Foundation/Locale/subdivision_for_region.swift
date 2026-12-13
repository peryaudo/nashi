// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_subdivision_for_region(_ r: Recorder) {
    for s in ["US", "GB", "001", "ZZ", "DE", ""] {
        r.record("i:" + s, Locale.Subdivision.subdivision(for: Locale.Region(s)).identifier)
    }
}
