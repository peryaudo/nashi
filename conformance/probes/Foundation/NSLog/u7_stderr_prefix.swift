// SPDX-License-Identifier: Apache-2.0
// U7: the shape of what precedes the message; neither time nor process id is recorded.
import Foundation
import ProbeKit

// The bytes written to descriptor 2 while body runs, read back from an unnamed temporary file.
private func standardError(during body: () -> Void) -> String? {
    guard let file = tmpfile() else { return nil }
    defer { fclose(file) }
    let saved = dup(2)
    guard saved >= 0 else { return nil }
    defer { close(saved) }
    guard dup2(fileno(file), 2) >= 0 else { return nil }
    body()
    dup2(saved, 2)
    lseek(fileno(file), 0, SEEK_SET)
    var bytes: [UInt8] = []
    var chunk = [UInt8](repeating: 0, count: 1024)
    while true {
        let count = read(fileno(file), &chunk, chunk.count)
        if count <= 0 { break }
        bytes += chunk[0..<count]
    }
    return String(decoding: bytes, as: UTF8.self)
}

func probe_Foundation_NSLog_u7_stderr_prefix(_ r: Recorder) {
    guard let text = standardError(during: {
        NSLog("prefix-marker")
    }) else {
        r.record("capture", false)
        return
    }
    let shape = "0000-00-00 00:00:00"
    let head = text.prefix(shape.count)
    r.record("starts_with_date_time", head.count == shape.count && zip(head, shape).allSatisfy {
        $1 == "0" ? $0.isASCII && $0.isNumber : $0 == $1
    })
    r.record("bracket_and_process_id", text.contains("[\(getpid())"))
}
