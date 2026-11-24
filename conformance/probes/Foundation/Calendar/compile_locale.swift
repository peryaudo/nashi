// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_locale(_ r: Recorder) {
    let path: WritableKeyPath<Calendar, Locale?> = \Calendar.locale
    _ = path
    r.record("compiled", true)
}
