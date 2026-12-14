// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_authchallengedisposition_negative(_ r: Recorder) {
    r.record("result", URLSession.AuthChallengeDisposition(rawValue: -1)?.rawValue)
}
