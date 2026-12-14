// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct FileResult: Sendable {
    let returnedURL: Bool
    let existsInCallback: Bool?
    let pathExtension: String?
    let errorDomain: String?
    let errorCode: Int?
}

private final class FileObservation: @unchecked Sendable {
    private let lock = NSLock()
    private var result: FileResult?

    func store(_ result: FileResult) {
        lock.lock()
        defer { lock.unlock() }
        self.result = result
    }

    func read() -> FileResult? {
        lock.lock()
        defer { lock.unlock() }
        return result
    }
}

func probe_Foundation_NSItemProvider_load_temporary_file_unnamed_jpeg(_ r: Recorder) {
    // A 1 × 1 grayscale JPEG generated for this probe.
    let bytes = Data(base64Encoded:
        "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAxNDQ0Hyc5PTgyPC4zNDL/wAALCAABAAEBAREA/8QAFAABAAAAAAAAAAAAAAAAAAAAAP/EABQQAQAAAAAAAAAAAAAAAAAAAAD/2gAIAQEAAD8AP//Z"
    )!
    let provider = NSItemProvider()
    provider.registerDataRepresentation(forTypeIdentifier: "public.jpeg", visibility: .all) { done in
        done(bytes, nil)
        return nil
    }

    let observation = FileObservation()
    _ = provider.loadFileRepresentation(forTypeIdentifier: "public.jpeg") { url, error in
        let nsError = error as NSError?
        observation.store(FileResult(
            returnedURL: url != nil,
            existsInCallback: url.map { FileManager.default.fileExists(atPath: $0.path) },
            pathExtension: url?.pathExtension,
            errorDomain: nsError?.domain,
            errorCode: nsError?.code
        ))
    }
    _ = ProbeRunLoop.run(until: { observation.read() != nil }, timeout: 0.25)
    let result = observation.read()
    r.record("callback_received", result != nil)
    r.record("returned_url", result?.returnedURL)
    r.record("exists_in_callback", result?.existsInCallback)
    r.record("extension", result?.pathExtension)
    r.record("error_domain", result?.errorDomain)
    r.record("error_code", result?.errorCode)
}
