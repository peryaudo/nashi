// SPDX-License-Identifier: Apache-2.0
// N13: the raw string of the memory key and what property(forKey:) answers for the static key, a rebuilt key, an unrelated and an empty key.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_memory_key_raw_and_rebuilt(_ r: Recorder) {
    let key = Stream.PropertyKey.dataWrittenToMemoryStreamKey
    r.record("raw", key.rawValue)
    let s = OutputStream(toMemory: ())
    s.open()
    let bytes: [UInt8] = [1, 2, 3]
    _ = s.write(bytes, maxLength: 3)
    let a = s.property(forKey: key) as? Data
    let b = s.property(forKey: Stream.PropertyKey(rawValue: key.rawValue)) as? Data
    r.record("static", a.map { $0.map { Int($0) } })
    r.record("rebuilt", b.map { $0.map { Int($0) } })
    r.record("rebuilt_equal_key", Stream.PropertyKey(rawValue: key.rawValue) == key)
    r.record("unrelated_nil", s.property(forKey: Stream.PropertyKey(rawValue: "nashi.unrelated")) == nil)
    r.record("empty_nil", s.property(forKey: Stream.PropertyKey(rawValue: "")) == nil)
    s.close()
}
