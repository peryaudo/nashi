// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Observation<Value: Sendable>: @unchecked Sendable {
    private let condition = NSCondition()
    private var values: [Value] = []

    func append(_ value: Value) {
        condition.lock()
        values.append(value)
        condition.signal()
        condition.unlock()
    }

    func read() -> [Value] {
        condition.lock()
        defer { condition.unlock() }
        return values
    }

    func wait(for count: Int = 1, seconds: Double = 0.25) -> [Value] {
        condition.lock()
        defer { condition.unlock() }
        let deadline = Date(timeIntervalSinceNow: seconds)
        while values.count < count && condition.wait(until: deadline) {}
        return values
    }
}

private func errorFields(_ error: (any Error)?) -> [String?] {
    guard let error = error as NSError? else { return [nil, nil, nil] }
    return [error.domain, String(error.code), error.localizedDescription]
}

func probe_Foundation_NSItemProvider_load_temporary_file_named(_ r: Recorder) {
    let p = NSItemProvider()
    p.suggestedName = "report.txt"
    p.registerDataRepresentation(forTypeIdentifier: "public.utf8-plain-text", visibility: .all) { done in
        done(Data([65, 66]), nil)
        return nil
    }
    let urls = Observation<URL?>()
    let result = Observation<[String?]>()
    _ = p.loadFileRepresentation(forTypeIdentifier: "public.utf8-plain-text") { url, error in
        let exists = url.map { FileManager.default.fileExists(atPath: $0.path) }
        let bytes = url.flatMap { try? Data(contentsOf: $0) }
        urls.append(url)
        result.append([
            exists.map(String.init),
            bytes.map { Array($0).map(String.init).joined(separator: ",") },
            url?.pathExtension,
            url.map { String($0.lastPathComponent == "report.txt") }
        ] + errorFields(error))
    }
    _ = ProbeRunLoop.run(until: { !result.read().isEmpty }, timeout: 0.25)
    r.record("inside_callback", result.read().first)
    if let url = urls.read().first ?? nil {
        let removed = ProbeRunLoop.run(until: { !FileManager.default.fileExists(atPath: url.path) }, timeout: 0.25)
        r.record("removed", removed)
    } else {
        r.record("removed", nil as Bool?)
    }
}
