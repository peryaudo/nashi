// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_zero_padding(_ r: Recorder) {
    r.record("german", String(format: "[%012d][%012d][%012.2f][%+012d][%-012d]", locale: Locale(identifier: "de_DE"),
        1234567, -1234567, -1234.5, 42, 42))
    r.record("french", String(format: "[%012d][%012d][%012.2f][%+012d][%-012d]", locale: Locale(identifier: "fr_FR"),
        1234567, -1234567, -1234.5, 42, 42))
}
