// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_c_alternative_password_certificates(_ r: Recorder) {
    let value = URLCredential(user: "u", password: "", persistence: .forSession)
    r.record("certificateCount", value.certificates.count)
}
