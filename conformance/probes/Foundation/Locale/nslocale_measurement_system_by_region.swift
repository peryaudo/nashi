// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_by_region(_ r: Recorder) {
    let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".map { String($0) }
    var regions = ["001", "150", "419"]
    for a in letters { for b in letters { regions.append(a + b) } }
    var others: [String: [String]] = [:]
    var metric = 0
    for region in regions {
        let value = (NSLocale(localeIdentifier: "en_" + region).object(forKey: .measurementSystem) as? String) ?? "none"
        if value == "Metric" { metric += 1 } else { others[value, default: []].append(region) }
    }
    r.record("metricCount", metric)
    r.record("others", others)
}
