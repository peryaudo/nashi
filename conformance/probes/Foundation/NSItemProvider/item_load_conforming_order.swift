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

func probe_Foundation_NSItemProvider_item_load_conforming_order(_ r: Recorder) {
    let registrations: [(String, [UInt8])] = [
        ("public.utf8-plain-text", [65]),
        ("public.utf16-plain-text", [66])
    ]
    for (key, types) in [("forward", registrations), ("reverse", Array(registrations.reversed()))] {
        let p = NSItemProvider()
        for (identifier, bytes) in types {
            p.registerDataRepresentation(forTypeIdentifier: identifier, visibility: .all) { done in
                done(Data(bytes), nil)
                return nil
            }
        }
        let result = Observation<[String?]>()
        p.loadItem(forTypeIdentifier: "public.plain-text") { value, error in
            let kind = value.map { item -> String in
                if item is NSString { return "NSString" }
                if item is NSData { return "NSData" }
                if item is NSURL { return "NSURL" }
                return "other"
            }
            let string = (value as? NSString).map { $0 as String }
            let bytes = (value as? Data).map { Array($0).map(String.init).joined(separator: ",") }
            result.append([kind, string, bytes] + errorFields(error))
        }
        _ = ProbeRunLoop.run(until: { !result.read().isEmpty }, timeout: 0.25)
        r.record(key, result.read().first)
    }
}
