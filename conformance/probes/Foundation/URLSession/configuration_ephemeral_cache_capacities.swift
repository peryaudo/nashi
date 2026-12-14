// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_configuration_ephemeral_cache_capacities(_ r: Recorder) {
    let configuration = URLSessionConfiguration.ephemeral
    let cache = configuration.urlCache
    r.record("memoryCapacity", cache?.memoryCapacity)
    r.record("diskCapacity", cache?.diskCapacity)
}
