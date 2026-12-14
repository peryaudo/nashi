// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_delayedrequestdisposition_negative(_ r: Recorder) {
    r.record("result", URLSession.DelayedRequestDisposition(rawValue: -1)?.rawValue)
}
