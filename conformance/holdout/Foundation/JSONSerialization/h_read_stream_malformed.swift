// SPDX-License-Identifier: Apache-2.0
// U20: diagnostic from stream and data overloads.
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
private func outcome(_ read: () throws -> Any) -> [String: Any] {
    do {
        return ["value": try read()]
    } catch {
        return ["error": describe(error)]
    }
}

func probe_Foundation_JSONSerialization_h_read_stream_malformed(_ r: Recorder) {
    let data = Data("{\"a\":".utf8)
    let stream = InputStream(data: data)
    stream.open()
    defer { stream.close() }
    r.record("stream", outcome { try JSONSerialization.jsonObject(with: stream) })
    r.record("data", outcome { try JSONSerialization.jsonObject(with: data) })
}
