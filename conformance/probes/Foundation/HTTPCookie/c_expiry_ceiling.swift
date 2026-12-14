// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_expiry_ceiling(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [
        .name: "a", .value: "1", .domain: "example.com", .path: "/"
    ]
    let day: TimeInterval = 86_400
    let ceiling = 400 * day

    func observe(_ label: String, attributes: [HTTPCookiePropertyKey: Any],
                 reference: Date, requested: Date, explicitCreation: Date? = nil) {
        let cookie = HTTPCookie(properties: required.merging(attributes) { _, new in new })
        let after = Date()
        r.record(label + "_created", cookie != nil)
        r.record(label + "_has_expiry", cookie?.expiresDate != nil)
        guard let expiry = cookie?.expiresDate else { return }
        r.record(label + "_matches_requested", abs(expiry.timeIntervalSince(requested)) < 1)
        r.record(label + "_at_construction_ceiling",
                 expiry >= reference.addingTimeInterval(ceiling - 1)
                 && expiry <= after.addingTimeInterval(ceiling + 1))
        if let explicitCreation {
            r.record(label + "_at_explicit_creation_ceiling",
                     abs(expiry.timeIntervalSince(explicitCreation) - ceiling) < 1)
        }
    }

    for (label, offset) in [("below", -2.0), ("at", 0.0), ("above", 2.0)] {
        let before = Date()
        let expiry = before.addingTimeInterval(ceiling + offset)
        observe(label, attributes: [.expires: expiry], reference: before, requested: expiry)
    }

    // Use the creation entry returned by the public properties dictionary.
    let createdKey = HTTPCookiePropertyKey(rawValue: "Created")
    let before = Date()
    let donor = HTTPCookie(properties: required)
    if let created = donor?.properties?[createdKey] as? NSNumber {
        let backdate = 30 * day
        let expiry = before.addingTimeInterval(ceiling + day)
        observe("explicit_creation", attributes: [
            createdKey: NSNumber(value: created.doubleValue - backdate), .expires: expiry
        ], reference: before, requested: expiry, explicitCreation: before.addingTimeInterval(-backdate))
    } else {
        r.record("explicit_creation_available", false)
    }
}
