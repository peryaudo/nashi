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

func probe_Foundation_NSItemProvider_alternate_file_load_in_place(_ r: Recorder) {
    let fm = FileManager.default
    let url = fm.temporaryDirectory.appendingPathComponent("nashi-itemprovider-sample-place.txt")
    defer { try? fm.removeItem(at: url) }
    try! Data([78, 79]).write(to: url)
    let p = NSItemProvider()
    p.registerFileRepresentation(forTypeIdentifier: "public.plain-text", fileOptions: .openInPlace, visibility: .all) { done in
        done(url, false, nil)
        return nil
    }
    let result = Observation<[String?]>()
    _ = p.loadInPlaceFileRepresentation(forTypeIdentifier: "public.plain-text") { loaded, isInPlace, error in
        result.append([loaded.map { String($0 == url) }, String(isInPlace)] + errorFields(error))
    }
    _ = ProbeRunLoop.run(until: { !result.read().isEmpty }, timeout: 0.25)
    r.record("result", result.read().first)
}
