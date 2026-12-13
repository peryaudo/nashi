// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_NetworkServiceType_raw_video(_ r: Recorder) {
    r.record("raw", NSURLRequest.NetworkServiceType.video.rawValue)
}
