// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_CachePolicy_raw_reloadIgnoringLocalCacheData(_ r: Recorder) {
    r.record("raw", NSURLRequest.CachePolicy.reloadIgnoringLocalCacheData.rawValue)
}
