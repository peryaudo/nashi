// SPDX-License-Identifier: Apache-2.0
// Values of a new NSCache, and its name after setting it.
import Foundation
import ProbeKit

func probe_Foundation_NSCacheLimits_defaults_and_name(_ r: Recorder) {
    let cache = NSCache<NSString, NSString>()
    r.record("name", cache.name)
    r.record("count_limit", cache.countLimit)
    r.record("total_cost_limit", cache.totalCostLimit)
    r.record("delegate_is_nil", cache.delegate == nil)
    cache.name = "thumbnails"
    r.record("name_set", cache.name)
}
