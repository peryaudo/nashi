// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// Request this probe alone on the oracle to make this the first canonicalization.
func probe_Foundation_URLProtocol_canonical_accept_language_fresh_ja_pair(_ r: Recorder) {
    let defaults = UserDefaults.standard
    let domain = UserDefaults.argumentDomain
    let saved = defaults.volatileDomain(forName: domain)
    defer { defaults.setVolatileDomain(saved, forName: domain) }

    var arguments = saved
    arguments["AppleLanguages"] = ["ja-JP", "en-GB"]
    defaults.setVolatileDomain(arguments, forName: domain)

    let request = URLRequest(url: URL(string: "https://example.invalid/resource")!)
    let preferred = Locale.preferredLanguages
    let canonical = URLProtocol.canonicalRequest(for: request)
    r.record("preferredLanguages", preferred)
    r.record("acceptLanguage", canonical.value(forHTTPHeaderField: "Accept-Language"))
}
