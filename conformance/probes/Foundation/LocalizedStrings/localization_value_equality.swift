// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_localization_value_equality(_ r: Recorder) {
    let literal: String.LocalizationValue = "a"
    let constructed = String.LocalizationValue("a")
    r.record("same", constructed == literal)
    r.record("different", constructed == String.LocalizationValue("b"))
    r.record("empty", String.LocalizationValue("") == "")
}
