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

func probe_Foundation_NSItemProvider_load_temporary_file_unnamed_png(_ r: Recorder) {
    // A 1 × 1 RGB PNG with one red pixel.
    let png = Data(base64Encoded:
        "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC"
    )!
    let provider = NSItemProvider()
    provider.registerDataRepresentation(forTypeIdentifier: "public.png", visibility: .all) { done in
        done(png, nil)
        return nil
    }

    let observation = FileObservation()
    _ = provider.loadFileRepresentation(forTypeIdentifier: "public.png") { url, error in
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
