// SPDX-License-Identifier: Apache-2.0
// U8: which call's result is printed when description(withLocale:) changes between calls.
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

private final class CountingLocalized: NSObject {
    var calls = 0
    #if canImport(ObjectiveC)
    @objc(descriptionWithLocale:)
    #endif
    func description(withLocale locale: Any?) -> String {
        calls += 1
        return "call-\(calls);"
    }
}

func probe_Foundation_NSLog_u8_printed_localized(_ r: Recorder) {
    let object = CountingLocalized()
    guard let text = standardError(during: {
        NSLog("%@", object)
    }) else {
        r.record("capture", false)
        return
    }
    r.record("calls", object.calls)
    r.record("printed", text.components(separatedBy: "call-").dropFirst().compactMap {
        Int($0.prefix(while: { $0.isNumber }))
    })
}
