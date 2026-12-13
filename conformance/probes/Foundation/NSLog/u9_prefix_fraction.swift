// SPDX-License-Identifier: Apache-2.0
// U9: what follows the seconds of the time stamp; no digit of the time is recorded.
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

func probe_Foundation_NSLog_u9_prefix_fraction(_ r: Recorder) {
    guard let text = standardError(during: {
        NSLog("fraction-marker")
    }) else {
        r.record("capture", false)
        return
    }
    let rest = text.dropFirst("0000-00-00 00:00:00".count)
    let digits = rest.hasPrefix(".") ? rest.dropFirst().prefix(while: { $0.isNumber }) : ""
    r.record("fraction_digits", digits.count)
    let after = digits.isEmpty ? rest : rest.dropFirst(1 + digits.count)
    r.record("offset_sign_follows", after.hasPrefix("+") || after.hasPrefix("-"))
    r.record("space_follows", after.hasPrefix(" "))
}
