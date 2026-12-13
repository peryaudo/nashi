// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_special_values(_ r: Recorder) {
    r.record("german", String(format: "[%.2f][%e][%g][%F][%10.2f][%.2f]", locale: Locale(identifier: "de_DE"),
        Double.nan, Double.infinity, -Double.infinity, Double.infinity, Double.nan, -0.0))
    r.record("french", String(format: "[%.2f][%e][%g][%F][%10.2f][%.2f]", locale: Locale(identifier: "fr_FR"),
        Double.nan, Double.infinity, -Double.infinity, Double.infinity, Double.nan, -0.0))
}
