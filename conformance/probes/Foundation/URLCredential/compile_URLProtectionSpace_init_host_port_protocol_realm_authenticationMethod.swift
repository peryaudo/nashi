// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLProtectionSpace_init_host_port_protocol_realm_authenticationMethod(_ r: Recorder) {
    func checkDeclaration() {
        let _: (String, Int, String?, String?, String?) -> URLProtectionSpace = URLProtectionSpace.init(host:port:protocol:realm:authenticationMethod:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
