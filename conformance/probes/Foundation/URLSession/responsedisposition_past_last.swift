// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_responsedisposition_past_last(_ r: Recorder) {
    r.record("result", URLSession.ResponseDisposition(rawValue: 4)?.rawValue)
}
