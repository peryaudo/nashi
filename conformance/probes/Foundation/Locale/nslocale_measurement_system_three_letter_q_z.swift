// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_three_letter_q_z(_ r: Recorder) {
    let letters = "abcdefghijklmnopqrstuvwxyz".map { String($0) }
    var others: [String: [String]] = [:]
    var metric = 0
    for a in "qrstuvwxyz".map({ String($0) }) {
        for b in letters {
            for c in letters {
                let id = a + b + c
                autoreleasepool {
                    let value = (NSLocale(localeIdentifier: id).object(forKey: .measurementSystem) as? String) ?? "none"
                    if value == "Metric" { metric += 1 } else { others[value, default: []].append(id) }
                }
            }
        }
    }
    r.record("metricCount", metric)
    r.record("others", others)
}
