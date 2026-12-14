// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ResultBox<Value: Sendable>: @unchecked Sendable {
    private let lock = NSLock()
    private var result: Value?

    func set(_ value: Value) {
        lock.lock()
        defer { lock.unlock() }
        result = value
    }

    func get() -> Value? {
        lock.lock()
        defer { lock.unlock() }
        return result
    }
}

private func errorFields(_ error: (any Error)?) -> [String?] {
    guard let error = error as NSError? else { return [nil, nil, nil] }
    return [error.domain, String(error.code), error.localizedDescription]
}

func probe_Foundation_NSItemProvider_file_load_in_place_coordinated(_ r: Recorder) {
    let fm = FileManager.default
    let url = fm.temporaryDirectory.appendingPathComponent("nashi-provider-coordinated.txt")
    defer { try? fm.removeItem(at: url) }
    try! Data([65, 66]).write(to: url)
    let provider = NSItemProvider()
    provider.registerFileRepresentation(forTypeIdentifier: "public.plain-text", fileOptions: .openInPlace, visibility: .all) { completion in
        completion(url, true, nil)
        return nil
    }
    let result = ResultBox<[String?]>()
    _ = provider.loadInPlaceFileRepresentation(forTypeIdentifier: "public.plain-text") { loaded, inPlace, error in
        result.set([loaded.map { String($0 == url) }, String(inPlace)] + errorFields(error))
    }
    _ = ProbeRunLoop.run(until: { result.get() != nil }, timeout: 0.25)
    r.record("same_url_in_place_and_error", result.get())
}
