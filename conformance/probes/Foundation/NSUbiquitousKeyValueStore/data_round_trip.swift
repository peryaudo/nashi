// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_data_round_trip(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.data_round_trip"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(Data([0, 128, 255]), forKey: key)
    r.record("immediate", s.data(forKey: key).map { Array($0) })
    _ = s.synchronize()
    r.record("synchronized", s.data(forKey: key).map { Array($0) })
    ProbeRunLoop.run(for: 0.8)
    r.record("later", s.data(forKey: key).map { Array($0) })
}
