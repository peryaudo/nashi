// SPDX-License-Identifier: Apache-2.0
// U32: writing an invalid object to an open memory stream.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_write_stream_invalid_key(_ r: Recorder) {
    let stream = OutputStream(toMemory: ())
    let object = [1: 1] as NSDictionary
    r.record("isValidWithoutFragments", JSONSerialization.isValidJSONObject(object))
    stream.open()
    defer { stream.close() }
    var error: NSError?
    let count = JSONSerialization.writeJSONObject(["1": 1] as NSDictionary, to: stream, options: [], error: &error)
    r.record("neighborCount", count)
    r.record("neighborErrorDomain", error?.domain)
    r.record("neighborErrorCode", error?.code)
    let bytes = stream.property(forKey: .dataWrittenToMemoryStreamKey) as? Data
    r.record("neighborBytes", bytes.map { Array($0) })
}
