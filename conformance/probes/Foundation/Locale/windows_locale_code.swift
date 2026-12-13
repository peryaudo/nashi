// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_windows_locale_code(_ r: Recorder) {
    for s in ["en_US", "ja_JP", "fr", "xx", "de_DE", ""] {
        r.record("to:" + s, Locale.windowsLocaleCode(fromIdentifier: s))
    }
    for c in [1033, 1041, 1036, 0, -1, 0x7FFFFFFF, 1031, 2057] {
        r.record("from:\(c)", Locale.identifier(fromWindowsLocaleCode: c))
    }
}
