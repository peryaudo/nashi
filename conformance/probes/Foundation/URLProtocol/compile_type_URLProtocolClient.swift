// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_compile_type_URLProtocolClient(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: NSObjectProtocol & Sendable>(_ client: T) {}
        func checkClient(_ client: any URLProtocolClient) { require(client) }
        _ = checkClient
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
