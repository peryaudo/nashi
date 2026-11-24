// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_empty_percent_encoded_defaults(_ r: Recorder) {
    let c = URLComponents()
    r.record("percentEncodedUser", c.percentEncodedUser)
    r.record("percentEncodedPassword", c.percentEncodedPassword)
    r.record("percentEncodedHost", c.percentEncodedHost)
    r.record("encodedHost", c.encodedHost)
    r.record("percentEncodedPath", c.percentEncodedPath)
    r.record("percentEncodedQuery", c.percentEncodedQuery)
    r.record("percentEncodedFragment", c.percentEncodedFragment)
    r.record("percentEncodedQueryItemsIsNil", c.percentEncodedQueryItems == nil)
}
