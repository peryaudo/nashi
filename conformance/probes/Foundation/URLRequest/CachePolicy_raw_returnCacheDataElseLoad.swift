// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_CachePolicy_raw_returnCacheDataElseLoad(_ r: Recorder) {
    r.record("raw", NSURLRequest.CachePolicy.returnCacheDataElseLoad.rawValue)
}
