// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_digits(_ r: Recorder) {
    r.record("arabic", String(format: "%d %.1f", locale: Locale(identifier: "ar_EG"), 123, 4.5))
}
