// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_system_languages_full(_ r: Recorder) {
    r.record("all", Locale.Language.systemLanguages.map { $0.maximalIdentifier })
    r.record("minimal", Locale.Language.systemLanguages.map { $0.minimalIdentifier })
}
