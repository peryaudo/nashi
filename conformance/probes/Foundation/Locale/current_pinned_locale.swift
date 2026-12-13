// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_current_pinned_locale(_ r: Recorder) {
    let c = Locale.current
    r.record("current", c.identifier)
    r.record("autoupdating", Locale.autoupdatingCurrent.identifier)
    r.record("nsCurrent", NSLocale.current.identifier)
    r.record("nsAutoupdating", NSLocale.autoupdatingCurrent.identifier)
    r.record("system", NSLocale.system.identifier)
    r.record("preferredLanguages", Locale.preferredLanguages)
    r.record("nsPreferredLanguages", NSLocale.preferredLanguages)
    r.record("preferredLocales", Locale.preferredLocales.map { $0.identifier })
    let systems = Locale.Language.systemLanguages
    r.record("systemLanguagesCount", systems.count)
    r.record("systemLanguagesFirst", systems.prefix(5).map { $0.maximalIdentifier })
}
