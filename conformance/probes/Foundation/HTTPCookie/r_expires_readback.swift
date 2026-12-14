// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_r_expires_readback(_ r: Recorder) {
    let address = URL(string: "https://www.example.com/dir/page")!
    let cases: [(String, String, Date?)] = [
        ("past", "Expires=Wed, 21 Oct 2015 07:28:00 GMT", Date(timeIntervalSince1970: 1_445_412_480)),
        ("future", "Expires=Wed, 21 Oct 2037 07:28:00 GMT", Date(timeIntervalSince1970: 2_139_722_880)),
        ("invalid", "expires=invalid", nil)
    ]
    for (label, attribute, expected) in cases {
        let before = Date()
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: [
            "Set-Cookie": "a=1; " + attribute
        ], for: address)
        let after = Date()
        let ceiling: TimeInterval = 400 * 86_400
        r.record(label + "_count", cookies.count)
        r.record(label + "_has_expiry", cookies.map { $0.expiresDate != nil })
        r.record(label + "_matches_header_date", cookies.map { $0.expiresDate == expected })
        r.record(label + "_at_ceiling", cookies.map { cookie in
            cookie.expiresDate.map {
                $0 >= before.addingTimeInterval(ceiling - 1) && $0 <= after.addingTimeInterval(ceiling + 1)
            }
        })
    }
}
