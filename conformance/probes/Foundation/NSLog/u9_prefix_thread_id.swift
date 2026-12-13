// SPDX-License-Identifier: Apache-2.0
// U9: what follows the process id inside the brackets; no id is recorded.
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

func probe_Foundation_NSLog_u9_prefix_thread_id(_ r: Recorder) {
    guard let text = standardError(during: {
        NSLog("thread-marker")
    }) else {
        r.record("capture", false)
        return
    }
    let parts = text.components(separatedBy: "[\(getpid())")
    let rest = parts.count > 1 ? parts[1] : ""
    let digits = rest.hasPrefix(":") ? rest.dropFirst().prefix(while: { $0.isNumber }) : ""
    r.record("colon_and_digits", !digits.isEmpty)
    let after = digits.isEmpty ? Substring(rest) : rest.dropFirst(1 + digits.count)
    r.record("then_bracket_space_message", after == "] thread-marker\n")
}
