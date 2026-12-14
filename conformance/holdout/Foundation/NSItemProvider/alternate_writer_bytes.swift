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

func probe_Foundation_NSItemProvider_alternate_writer_bytes(_ r: Recorder) {
    let object = "salut" as NSString
    let writer: any NSItemProviderWriting = object
    let types = type(of: writer).writableTypeIdentifiersForItemProvider
    let deadline = Date(timeIntervalSinceNow: 0.4)
    for (index, type) in types.enumerated() {
        let result = Observation<[String?]>()
        let progress = writer.loadData(withTypeIdentifier: type, forItemProviderCompletionHandler: { bytes, error in
            result.append([bytes.map { Array($0).map(String.init).joined(separator: ",") }, String(Thread.isMainThread)] + errorFields(error))
        })
        r.record("inline_on_main_\(index)", result.read().first?[1] == "true")
        r.record("no_progress_\(index)", progress == nil)
        _ = ProbeRunLoop.run(until: { !result.read().isEmpty }, timeout: max(0, deadline.timeIntervalSinceNow))
        r.record(type, result.read().first)
    }
}
