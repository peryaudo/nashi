// SPDX-License-Identifier: Apache-2.0
import Foundation
import Security
import ProbeKit

func probe_Foundation_URLCredential_c_identity_password(_ r: Recorder) {
    let value = URLCredential(user: "u", password: "p", persistence: .forSession)
    r.record("identityIsNil", value.identity == nil)
}
