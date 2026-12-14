// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_visibility_raw_values(_ r: Recorder) {
    let values: [NSItemProviderRepresentationVisibility] = [.all, .team, .ownProcess]
    let raw = values.map { $0.rawValue }
    r.record("raw", raw)
    r.record("round_trip", raw.map { NSItemProviderRepresentationVisibility(rawValue: $0)?.rawValue })
    r.record("unused", NSItemProviderRepresentationVisibility(rawValue: 99)?.rawValue)
}
