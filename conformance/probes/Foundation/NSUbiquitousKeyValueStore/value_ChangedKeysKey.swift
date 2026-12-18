// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_value_ChangedKeysKey(_ r: Recorder) {
    r.record("value", NSUbiquitousKeyValueStoreChangedKeysKey)
}
