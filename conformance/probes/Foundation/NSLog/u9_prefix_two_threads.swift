// SPDX-License-Identifier: Apache-2.0
// U9: whether the field after the process id follows the calling thread.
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

func probe_Foundation_NSLog_u9_prefix_two_threads(_ r: Recorder) {
    let done = DispatchSemaphore(value: 0)
    guard let text = standardError(during: {
        NSLog("here")
        NSLog("here")
        Thread {
            NSLog("there")
            done.signal()
        }.start()
        done.wait()
    }) else {
        r.record("capture", false)
        return
    }
    // What stands between the process id and the closing bracket on each line.
    let fields = text.split(separator: "\n").compactMap { line -> String? in
        let parts = line.components(separatedBy: "[\(getpid())")
        guard parts.count > 1, let end = parts[1].firstIndex(of: "]") else { return nil }
        return String(parts[1][..<end])
    }
    r.record("lines_with_field", fields.count)
    r.record("same_on_one_thread", fields.count == 3 && fields[0] == fields[1])
    r.record("differs_on_other_thread", fields.count == 3 && fields[0] != fields[2])
}
