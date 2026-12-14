// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_responsedisposition_negative(_ r: Recorder) {
    r.record("result", URLSession.ResponseDisposition(rawValue: -1)?.rawValue)
}
