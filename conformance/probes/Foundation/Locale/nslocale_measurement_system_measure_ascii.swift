// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_measure_ascii(_ r: Recorder) {
    // The nonmetric default distinguishes an ignored override from a metric result.
    for byte in 0x20...0x7E {
        let character = UnicodeScalar(byte)!
        let identifier = "en_US@measure=a\(character)b"
        let locale = NSLocale(localeIdentifier: identifier)
        r.record("ascii_\(byte)", locale.object(forKey: .measurementSystem) as? String)
    }
}
