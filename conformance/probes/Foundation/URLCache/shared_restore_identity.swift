// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_shared_restore_identity(_ r: Recorder) {
    let original = URLCache.shared
    let replacement = URLCache(memoryCapacity: 32768, diskCapacity: 0, directory: nil)
    URLCache.shared = replacement
    r.record("assignedIdentity", URLCache.shared === replacement)
    URLCache.shared = original
    r.record("restoredIdentity", URLCache.shared === original)
}
