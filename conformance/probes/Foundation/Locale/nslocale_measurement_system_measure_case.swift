// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_measure_case(_ r: Recorder) {
    // Use the opposite region so that a recognized override differs from both fallbacks.
    for (base, region) in [("ussystem", "en_GB"), ("uksystem", "en_US")] {
        let letters = Array(base.utf8)
        for mask in 0..<(1 << letters.count) {
            let bytes = letters.enumerated().map { index, letter in
                (mask & (1 << index)) == 0 ? letter : letter - 0x20
            }
            let value = String(decoding: bytes, as: UTF8.self)
            let locale = NSLocale(localeIdentifier: "\(region)@measure=\(value)")
            r.record(value, locale.object(forKey: .measurementSystem) as? String)
        }
    }
}
