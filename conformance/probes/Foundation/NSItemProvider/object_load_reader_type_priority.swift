// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class TypePriorityReader: NSObject, NSItemProviderReading {
    static var readableTypeIdentifiersForItemProvider: [String] {
        ["public.plain-text", "public.image"]
    }

    let receivedType: String
    let receivedData: Data

    required init(receivedType: String, receivedData: Data) {
        self.receivedType = receivedType
        self.receivedData = receivedData
        super.init()
    }

    static func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
        self.init(receivedType: typeIdentifier, receivedData: data)
    }
}

private struct ReaderResult: Sendable {
    let identifier: String?
    let bytes: [UInt8]?
    let errorDomain: String?
    let errorCode: Int?
}

private final class ReaderObservation: @unchecked Sendable {
    private let lock = NSLock()
    private var result: ReaderResult?

    func store(_ result: ReaderResult) {
        lock.lock()
        defer { lock.unlock() }
        self.result = result
    }

    func read() -> ReaderResult? {
        lock.lock()
        defer { lock.unlock() }
        return result
    }
}

func probe_Foundation_NSItemProvider_object_load_reader_type_priority(_ r: Recorder) {
    let provider = NSItemProvider()
    provider.registerDataRepresentation(forTypeIdentifier: "public.image", visibility: .all) { done in
        done(Data([1, 2, 3]), nil)
        return nil
    }
    provider.registerDataRepresentation(forTypeIdentifier: "public.utf8-plain-text", visibility: .all) { done in
        done(Data("text".utf8), nil)
        return nil
    }

    let observation = ReaderObservation()
    _ = provider.loadObject(ofClass: TypePriorityReader.self) {
        (object: (any NSItemProviderReading)?, error: (any Error)?) in
        let reader = object as? TypePriorityReader
        let nsError = error as NSError?
        observation.store(ReaderResult(
            identifier: reader?.receivedType,
            bytes: reader.map { Array($0.receivedData) },
            errorDomain: nsError?.domain,
            errorCode: nsError?.code
        ))
    }
    _ = ProbeRunLoop.run(until: { observation.read() != nil }, timeout: 0.25)
    let result = observation.read()
    r.record("callback_received", result != nil)
    r.record("reader_type_identifier", result?.identifier)
    r.record("reader_payload", result?.bytes)
    r.record("error_domain", result?.errorDomain)
    r.record("error_code", result?.errorCode)
}
