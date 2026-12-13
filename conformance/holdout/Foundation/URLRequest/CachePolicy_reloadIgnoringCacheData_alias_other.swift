// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_CachePolicy_reloadIgnoringCacheData_alias_other(_ r: Recorder) {
    r.record("same_raw", NSURLRequest.CachePolicy.reloadIgnoringCacheData.rawValue == NSURLRequest.CachePolicy.reloadIgnoringLocalCacheData.rawValue)
}
