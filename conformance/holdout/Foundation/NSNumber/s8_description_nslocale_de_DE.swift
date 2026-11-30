// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s8_description_nslocale_de_DE(_ r: Recorder) {
    let n = NSNumber(value: Double(1234.5))
    let viaNSLocale = n.description(withLocale: NSLocale(localeIdentifier: "de_DE"))
    let viaLocale = n.description(withLocale: Locale(identifier: "de_DE"))
    r.record("nsLocale", viaNSLocale)
    r.record("locale", viaLocale)
}
