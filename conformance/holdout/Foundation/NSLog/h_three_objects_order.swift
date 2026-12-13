// SPDX-License-Identifier: Apache-2.0
// U10: the order of description calls on three objects named out of argument order.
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

// Objects share one history: each description call appends its object's name, and returns a
// marker with the name and the position of that call in the history.
private final class History {
    var names: [String] = []
}

private final class Named: NSObject {
    let name: String
    let history: History
    init(_ name: String, _ history: History) {
        self.name = name
        self.history = history
    }
    override var description: String {
        history.names.append(name)
        return "{\(name)\(history.names.count)}"
    }
}

// The markers in the text, in the order they were printed.
private func printedMarkers(_ text: String) -> [String] {
    text.components(separatedBy: "{").dropFirst().map {
        String($0.prefix(while: { $0 != "}" }))
    }
}

func probe_Foundation_NSLog_h_three_objects_order(_ r: Recorder) {
    let history = History()
    let p = Named("p", history)
    let q = Named("q", history)
    let s = Named("s", history)
    guard let text = standardError(during: {
        withVaList([p, q, s]) { NSLogv("%3$@|%1$@|%2$@", $0) }
    }) else {
        r.record("capture", false)
        return
    }
    r.record("history", history.names)
    r.record("printed", printedMarkers(text))
}
