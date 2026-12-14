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

private struct Payload: Sendable {
    let bytes: Data?
    let error: [String?]
}

func probe_Foundation_NSItemProvider_attributed_protocol_round_trip(_ r: Recorder) {
    let key = NSAttributedString.Key("com.example.provider.review")
    let original = NSAttributedString(string: "Café", attributes: [key: "marked" as NSString])
    let writer: any NSItemProviderWriting = original
    let writable = writer.writableTypeIdentifiersForItemProvider ?? NSAttributedString.writableTypeIdentifiersForItemProvider
    r.record("writable", writable)
    r.record("readable", NSAttributedString.readableTypeIdentifiersForItemProvider)
    let deadline = Date(timeIntervalSinceNow: 0.45)
    for (index, identifier) in writable.enumerated() {
        let result = ResultBox<Payload>()
        _ = writer.loadData(withTypeIdentifier: identifier, forItemProviderCompletionHandler: { bytes, error in
            result.set(Payload(bytes: bytes, error: errorFields(error)))
        })
        _ = ProbeRunLoop.run(until: { result.get() != nil }, timeout: max(0, deadline.timeIntervalSinceNow))
        let prefix = "format_\(index)"
        r.record(prefix + "_completed", result.get() != nil)
        r.record(prefix + "_write_error", result.get()?.error)
        guard let bytes = result.get()?.bytes else { continue }
        r.record(prefix + "_has_payload", !bytes.isEmpty)
        let header = Array(bytes.prefix(8))
        if header.starts(with: [80, 75, 3, 4]) {
            r.record(prefix + "_payload_signature", "PK")
        } else if header.starts(with: Array("bplist00".utf8)) {
            r.record(prefix + "_payload_signature", "bplist00")
        } else if header.starts(with: [123, 92, 114, 116, 102]) {
            r.record(prefix + "_payload_signature", "RTF")
        } else {
            r.record(prefix + "_payload_signature", nil as String?)
        }
        do {
            let decoded = try NSAttributedString.object(withItemProviderData: bytes, typeIdentifier: identifier)
            r.record(prefix + "_read", "success")
            r.record(prefix + "_text", decoded.string)
            if decoded.length > 0 {
                r.record(prefix + "_attribute", decoded.attribute(key, at: 0, effectiveRange: nil) as? String)
                r.record(prefix + "_attribute_keys", decoded.attributes(at: 0, effectiveRange: nil).keys.map { $0.rawValue }.sorted())
            }
        } catch {
            r.record(prefix + "_read", "error")
            r.record(prefix + "_read_error", errorFields(error))
        }
    }
}
