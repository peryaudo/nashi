// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_storage_policy_invalid_max(_ r: Recorder) {
    r.record("isNil", URLCache.StoragePolicy(rawValue: UInt.max) == nil)
}
