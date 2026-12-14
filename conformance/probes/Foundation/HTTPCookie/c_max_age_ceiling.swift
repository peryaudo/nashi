// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_max_age_ceiling(_ r: Recorder) {
    let day = 86_400
    for days in [399, 400, 401] {
        let label = String(days)
        let before = Date()
        let cookie = HTTPCookie(properties: [
            .name: "a", .value: "1", .domain: "example.com", .path: "/",
            .version: "1", .maximumAge: String(days * day)
        ])
        let after = Date()
        r.record(label + "_created", cookie != nil)
        r.record(label + "_has_expiry", cookie?.expiresDate != nil)
        guard let expiry = cookie?.expiresDate else { continue }

        func matches(days: Int) -> Bool {
            let seconds = TimeInterval(days * day)
            return expiry >= before.addingTimeInterval(seconds - 1)
                && expiry <= after.addingTimeInterval(seconds + 1)
        }

        r.record(label + "_matches_max_age", matches(days: days))
        r.record(label + "_at_ceiling", matches(days: 400))
    }
}
