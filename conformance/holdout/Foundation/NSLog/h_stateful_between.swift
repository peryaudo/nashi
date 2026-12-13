// SPDX-License-Identifier: Apache-2.0
// U8: the printed results of two changing objects, one between literal text.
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

// Each description call returns a different marker that carries the call's index.
private final class Counting: NSObject {
    var calls = 0
    override var description: String {
        calls += 1
        return "call-\(calls);"
    }
}

// The call indices of the markers in the text, in the order they were printed.
private func printedIndices(_ text: String) -> [Int] {
    text.components(separatedBy: "call-").dropFirst().compactMap {
        Int($0.prefix(while: { $0.isNumber }))
    }
}

func probe_Foundation_NSLog_h_stateful_between(_ r: Recorder) {
    let left = Counting()
    let right = Counting()
    guard let text = standardError(during: {
        withVaList([left, Int32(3), right]) { NSLogv("<%@|%d|%@>", $0) }
    }) else {
        r.record("capture", false)
        return
    }
    r.record("calls", [left.calls, right.calls])
    r.record("printed", printedIndices(text))
}
