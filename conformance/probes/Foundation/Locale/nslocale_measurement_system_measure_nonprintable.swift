// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_measurement_system_measure_nonprintable(_ r: Recorder) {
    let codePoints = Array(0x01...0x1F) + [0x7F, 0x00E9, 0x3042, 0x1F600]
    for codePoint in codePoints {
        let scalar = UnicodeScalar(codePoint)!
        let locale = NSLocale(localeIdentifier: "en_US@measure=a\(scalar)b")
        r.record("scalar_\(codePoint)", locale.object(forKey: .measurementSystem) as? String)
    }
}
