// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_canonical_accept_language_short(_ r: Recorder) {
    let defaults = UserDefaults.standard
    let domain = UserDefaults.argumentDomain
    let saved = defaults.volatileDomain(forName: domain)
    defer { defaults.setVolatileDomain(saved, forName: domain) }

    let languages = ["fr-CA", "en-GB"]
    var arguments = saved
    arguments["AppleLanguages"] = languages
    defaults.setVolatileDomain(arguments, forName: domain)

    let request = URLRequest(url: URL(string: "https://example.invalid/resource")!)
    let canonical = URLProtocol.canonicalRequest(for: request)
    r.record("requestedLanguages", languages)
    r.record("preferredLanguages", Locale.preferredLanguages)
    r.record("acceptLanguage", canonical.value(forHTTPHeaderField: "Accept-Language"))
}
