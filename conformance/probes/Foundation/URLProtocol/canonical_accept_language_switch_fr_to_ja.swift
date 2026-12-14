// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// Request this probe alone on the oracle so the French call primes the process.
func probe_Foundation_URLProtocol_canonical_accept_language_switch_fr_to_ja(_ r: Recorder) {
    let defaults = UserDefaults.standard
    let domain = UserDefaults.argumentDomain
    let saved = defaults.volatileDomain(forName: domain)
    defer { defaults.setVolatileDomain(saved, forName: domain) }

    func recordCanonicalLanguage(_ languages: [String], phase: String) {
        var arguments = saved
        arguments["AppleLanguages"] = languages
        defaults.setVolatileDomain(arguments, forName: domain)

        let request = URLRequest(url: URL(string: "https://example.invalid/resource")!)
        let preferred = Locale.preferredLanguages
        let canonical = URLProtocol.canonicalRequest(for: request)
        r.record(phase + "PreferredLanguages", preferred)
        r.record(phase + "AcceptLanguage", canonical.value(forHTTPHeaderField: "Accept-Language"))
    }

    recordCanonicalLanguage(["fr-CA", "en-GB"], phase: "before")
    recordCanonicalLanguage(["ja-JP", "en-GB"], phase: "after")
}
