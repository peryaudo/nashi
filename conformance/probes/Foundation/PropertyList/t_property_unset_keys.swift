// SPDX-License-Identifier: Apache-2.0
// T15: property(forKey:) for an unset key on an input stream and on a buffer output stream, and the memory key on a buffer stream.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_property_unset_keys(_ r: Recorder) {
    let i = InputStream(data: Data([1]))
    i.open()
    r.record("input_custom", i.property(forKey: Stream.PropertyKey(rawValue: "nashi.none")) == nil)
    var buffer = [UInt8](repeating: 0, count: 2)
    buffer.withUnsafeMutableBufferPointer { p in
        let o = OutputStream(toBuffer: p.baseAddress!, capacity: 2)
        o.open()
        r.record("buffer_memory_key_nil", o.property(forKey: .dataWrittenToMemoryStreamKey) == nil)
        o.close()
    }
    let m = OutputStream(toMemory: ())
    r.record("memory_unopened_nil", m.property(forKey: .dataWrittenToMemoryStreamKey) == nil)
}
