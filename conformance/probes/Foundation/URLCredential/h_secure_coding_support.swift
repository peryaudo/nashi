// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_h_secure_coding_support(_ r: Recorder) {
    r.record("supportsSecureCoding", URLAuthenticationChallenge.supportsSecureCoding)
}
