// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_NetworkServiceType_raw_responsiveData(_ r: Recorder) {
    r.record("raw", NSURLRequest.NetworkServiceType.responsiveData.rawValue)
}
