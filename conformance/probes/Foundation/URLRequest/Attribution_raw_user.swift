// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_Attribution_raw_user(_ r: Recorder) {
    r.record("raw", NSURLRequest.Attribution.user.rawValue)
}
