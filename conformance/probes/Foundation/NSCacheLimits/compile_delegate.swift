// SPDX-License-Identifier: Apache-2.0
// Compile probe: a class conforming to NSCacheDelegate, with and without its method.
import Foundation
import ProbeKit

private final class Silent: NSObject, NSCacheDelegate {}

private final class Hearing: NSObject, NSCacheDelegate {
    func cache(_ cache: NSCache<AnyObject, AnyObject>, willEvictObject obj: Any) {}
}

func probe_Foundation_NSCacheLimits_compile_delegate(_ r: Recorder) {
    let delegates: [any NSCacheDelegate] = [Silent(), Hearing()]
    let objects: [any NSObjectProtocol] = delegates.map { $0 }
    r.record("compiled", objects.count)
}
