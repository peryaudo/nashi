// SPDX-License-Identifier: Apache-2.0
// U30: pretty-printed bytes in an open memory stream.
import Foundation
import ProbeKit

private func describe(_ error: Error) -> [String: Any] {
    let error = error as NSError
    var result: [String: Any] = [
        "domain": error.domain,
        "code": error.code,
        "userInfo": error.userInfo.mapValues { String(describing: $0) },
    ]
    if let index = error.userInfo["NSJSONSerializationErrorIndex"] as? NSNumber {
        result["index"] = index.intValue
    }
    return result
}

func probe_Foundation_JSONSerialization_write_stream_pretty(_ r: Recorder) {
    let object = ["a": [1]]
    let options: JSONSerialization.WritingOptions = .prettyPrinted
    let stream = OutputStream(toMemory: ())
    stream.open()
    defer { stream.close() }
    var error: NSError?
    let count = JSONSerialization.writeJSONObject(object, to: stream, options: options, error: &error)
    r.record("count", count)
    r.record("error", error.map { describe($0) })
    let bytes = stream.property(forKey: .dataWrittenToMemoryStreamKey) as? Data
    r.record("streamBytes", bytes.map { Array($0) })
    do {
        let data = try JSONSerialization.data(withJSONObject: object, options: options)
        r.record("dataBytes", Array(data))
    } catch {
        r.record("dataError", describe(error))
    }
}
