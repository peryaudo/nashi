// SPDX-License-Identifier: Apache-2.0
// U19: trailing JSON value and remaining stream bytes.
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

func probe_Foundation_JSONSerialization_read_stream_second_value(_ r: Recorder) {
    let data = Data("[1] [2]".utf8)
    let stream = InputStream(data: data)
    stream.open()
    defer { stream.close() }
    r.record("stream", outcome { try JSONSerialization.jsonObject(with: stream) })
    r.record("hasBytesAvailable", stream.hasBytesAvailable)
    if stream.hasBytesAvailable {
        var remaining = [UInt8](repeating: 0, count: data.count)
        let count = stream.read(&remaining, maxLength: remaining.count)
        r.record("remainingByteCount", count)
    }
}
