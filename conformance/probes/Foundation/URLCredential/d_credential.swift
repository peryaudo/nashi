// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_d_credential(_ r: Recorder) {
    let value = URLCredential(user: "probe-user-token", password: "probe-password-token", persistence: .forSession)
    r.record("containsUser", value.description.contains("probe-user-token"))
    r.record("containsPassword", value.description.contains("probe-password-token"))
}
