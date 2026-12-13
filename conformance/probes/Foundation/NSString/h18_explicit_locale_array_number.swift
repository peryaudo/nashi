// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h18_explicit_locale_array_number(_ r: Recorder) {
    let array = NSArray(object: NSNumber(value: 1.5))
    r.record("french", String(format: "%@", locale: Locale(identifier: "fr_FR"), array))
    r.record("noLocale", String(format: "%@", locale: nil, array))
}
