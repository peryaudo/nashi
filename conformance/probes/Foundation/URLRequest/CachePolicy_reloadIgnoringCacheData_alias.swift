// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_CachePolicy_reloadIgnoringCacheData_alias(_ r: Recorder) {
    let a = NSURLRequest.CachePolicy.reloadIgnoringCacheData
    r.record("raw", a.rawValue)
    r.record("equals_local", a == .reloadIgnoringLocalCacheData)
    r.record("equals_local_and_remote", a == .reloadIgnoringLocalAndRemoteCacheData)
}
