// SPDX-License-Identifier: Apache-2.0
// U7: lines written by four concurrent iterations stay whole.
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

func probe_Foundation_NSLog_u7_stderr_concurrent(_ r: Recorder) {
    guard let text = standardError(during: {
        DispatchQueue.concurrentPerform(iterations: 4) { i in
            for j in 0..<20 {
                NSLog("<%d:%d>", Int32(i), Int32(j))
            }
        }
    }) else {
        r.record("capture", false)
        return
    }
    let lines = text.split(separator: "\n")
    r.record("lines", lines.count)
    var whole = 0
    for i in 0..<4 {
        for j in 0..<20 where lines.filter({ $0.hasSuffix("<\(i):\(j)>") }).count == 1 {
            whole += 1
        }
    }
    r.record("whole_messages", whole)
}
