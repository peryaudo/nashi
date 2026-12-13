// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_default_booleans_struct_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let q = URLRequest(url: u)
    r.record("httpShouldHandleCookies", q.httpShouldHandleCookies)
    r.record("allowsCellularAccess", q.allowsCellularAccess)
    r.record("httpShouldUsePipelining", q.httpShouldUsePipelining)
    r.record("allowsExpensiveNetworkAccess", q.allowsExpensiveNetworkAccess)
    r.record("allowsConstrainedNetworkAccess", q.allowsConstrainedNetworkAccess)
    r.record("allowsUltraConstrainedNetworkAccess", q.allowsUltraConstrainedNetworkAccess)
    r.record("assumesHTTP3Capable", q.assumesHTTP3Capable)
    r.record("requiresDNSSECValidation", q.requiresDNSSECValidation)
    r.record("allowsPersistentDNS", q.allowsPersistentDNS)
}
