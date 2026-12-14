// SPDX-License-Identifier: Apache-2.0
// U31: writing to a memory stream that was never opened.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_write_stream_unopened(_ r: Recorder) {
    let stream = OutputStream(toMemory: ())
    r.record("statusBeforeOpen", stream.streamStatus.rawValue)
    stream.open()
    defer { stream.close() }
    var error: NSError?
    let count = JSONSerialization.writeJSONObject([1], to: stream, options: [], error: &error)
    r.record("neighborCount", count)
    r.record("neighborErrorDomain", error?.domain)
    r.record("neighborErrorCode", error?.code)
    let bytes = stream.property(forKey: .dataWrittenToMemoryStreamKey) as? Data
    r.record("neighborBytes", bytes.map { Array($0) })
}
