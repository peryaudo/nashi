// SPDX-License-Identifier: Apache-2.0
// Compile probe: the members of NSCache with their types.
import Foundation
import ProbeKit

private func useEveryMember(_ cache: NSCache<NSString, NSString>, _ key: NSString,
                  _ delegate: any NSCacheDelegate) {
    let _: NSCache<NSString, NSString> = NSCache()
    let _: String = cache.name
    cache.name = ""
    let _: Int = cache.countLimit
    cache.countLimit = 0
    let _: Int = cache.totalCostLimit
    cache.totalCostLimit = 0
    let _: Bool = cache.evictsObjectsWithDiscardedContent
    cache.evictsObjectsWithDiscardedContent = true
    let _: (any NSCacheDelegate)? = cache.delegate
    cache.delegate = delegate
    cache.delegate = nil
    let _: NSString? = cache.object(forKey: key)
    cache.setObject(key, forKey: key)
    cache.setObject(key, forKey: key, cost: 1)
    cache.removeObject(forKey: key)
    cache.removeAllObjects()
}

func probe_Foundation_NSCacheLimits_compile_members(_ r: Recorder) {
    _ = useEveryMember
    r.record("compiled", true)
}
