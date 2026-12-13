// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit


func probe_Foundation_URLComponents_NSURLComponents_members_setters(_ r: Recorder) {
    let o = NSURLComponents()
    o.scheme = "http"
    o.host = "example.org"
    o.port = NSNumber(value: 81)
    o.path = "/p q"
    o.query = "a=b"
    o.fragment = "f"
    r.record("string", o.string)
    r.record("percentEncodedPath", o.percentEncodedPath)
    r.record("port", o.port?.intValue)
    o.port = nil
    r.record("portNil", o.port == nil)
    o.path = nil
    r.record("pathAfterNil", o.path)
}
