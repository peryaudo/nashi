// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s8_description_nslocale_fr_FR(_ r: Recorder) {
    let n = NSNumber(value: Double(1234.5))
    let viaNSLocale = n.description(withLocale: NSLocale(localeIdentifier: "fr_FR"))
    let viaLocale = n.description(withLocale: Locale(identifier: "fr_FR"))
    r.record("nsLocale", viaNSLocale)
    r.record("locale", viaLocale)
}
