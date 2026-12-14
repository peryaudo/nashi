// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_c_certificates_password(_ r: Recorder) {
    let value = URLCredential(user: "u", password: "p", persistence: .forSession)
    r.record("certificateCount", value.certificates.count)
}
