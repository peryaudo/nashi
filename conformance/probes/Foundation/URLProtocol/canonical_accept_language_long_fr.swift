// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_canonical_accept_language_long_fr(_ r: Recorder) {
    let defaults = UserDefaults.standard
    let domain = UserDefaults.argumentDomain
    let saved = defaults.volatileDomain(forName: domain)
    defer { defaults.setVolatileDomain(saved, forName: domain) }

    let languages = ["fr-CA", "de-DE", "es-419", "pt-BR", "zh-Hant-TW", "ar", "it-IT", "nl-NL", "ko-KR", "sv-SE", "pl-PL"]
    var arguments = saved
    arguments["AppleLanguages"] = languages
    defaults.setVolatileDomain(arguments, forName: domain)

    let request = URLRequest(url: URL(string: "https://example.invalid/resource")!)
    let canonical = URLProtocol.canonicalRequest(for: request)
    r.record("requestedLanguages", languages)
    r.record("preferredLanguages", Locale.preferredLanguages)
    r.record("acceptLanguage", canonical.value(forHTTPHeaderField: "Accept-Language"))
}
