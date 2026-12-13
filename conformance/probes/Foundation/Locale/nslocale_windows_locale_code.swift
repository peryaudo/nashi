// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_windows_locale_code(_ r: Recorder) {
    for s in ["en_US", "ja_JP", "fr", "xx", ""] {
        r.record("to:" + s, NSLocale.windowsLocaleCode(fromLocaleIdentifier: s))
    }
    for c: UInt32 in [1033, 1041, 1036, 0, 0xFFFFFFFF] {
        r.record("from:\(c)", NSLocale.localeIdentifier(fromWindowsLocaleCode: c))
    }
}
