// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_equatable_encoded_and_unencoded_setters(_ r: Recorder) {
    var a = URLComponents()
    a.path = "a b"
    var b = URLComponents()
    b.percentEncodedPath = "a%20b"
    r.record("equal", a == b)
}
