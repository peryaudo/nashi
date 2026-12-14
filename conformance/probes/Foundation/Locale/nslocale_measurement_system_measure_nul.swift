// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_measure_nul(_ r: Recorder) {
    let values = [
        ("unknownPrefix", "a\0b"),
        ("usPrefix", "ussystem\0x"),
        ("nulOnly", "\0"),
        ("ukPrefix", "uksystem\0"),
    ]
    for (label, value) in values {
        let locale = NSLocale(localeIdentifier: "en_US@measure=\(value)")
        r.record(label, locale.object(forKey: .measurementSystem) as? String)
    }
}
