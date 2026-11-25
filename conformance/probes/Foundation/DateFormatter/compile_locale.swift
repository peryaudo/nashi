// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_locale(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, Locale?> = \DateFormatter.locale
    // Builds only when the property is implicitly unwrapped: a plain optional needs an unwrap here.
    let unwrapped: (DateFormatter) -> Locale = { $0.locale }
    _ = (path, unwrapped)
    r.record("compiled", true)
}
