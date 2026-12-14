// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class ResumeObserver: NSObject, URLSessionDownloadDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var events: [String] = []
    let invalidated = DispatchSemaphore(value: 0)

    func append(_ event: String) {
        lock.lock()
        events.append(event)
        lock.unlock()
    }

    func snapshot() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        return events
    }

    func urlSession(_ session: URLSession, didCreateTask task: URLSessionTask) { append("create") }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                    didResumeAtOffset fileOffset: Int64, expectedTotalBytes: Int64) {
        append("resume")
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64,
                    totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        append("write")
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        append("download")
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        append("complete")
    }

    func urlSession(_ session: URLSession, didBecomeInvalidWithError error: (any Error)?) {
        append("invalidate")
        invalidated.signal()
    }
}

func probe_Foundation_URLSession_async_download_empty_resume_data(_ r: Recorder) {
    let sessionObserver = ResumeObserver()
    let taskObserver = ResumeObserver()
    let session = URLSession(configuration: .ephemeral, delegate: sessionObserver, delegateQueue: nil)
    let returned = DispatchSemaphore(value: 0)
    Task.detached {
        defer {
            taskObserver.append("return")
            sessionObserver.append("return")
            returned.signal()
        }
        do {
            let (location, response) = try await session.download(resumeFrom: Data(), delegate: taskObserver)
            defer { try? FileManager.default.removeItem(at: location) }
            r.record("returnedFile", FileManager.default.fileExists(atPath: location.path))
            r.record("status", (response as? HTTPURLResponse)?.statusCode)
        } catch {
            let failure = error as NSError
            r.record("errorDomain", failure.domain)
            r.record("errorCode", failure.code)
        }
    }
    precondition(returned.wait(timeout: .now() + .milliseconds(350)) == .success, "Empty resume-data call did not return")
    session.finishTasksAndInvalidate()
    r.record("invalidated", sessionObserver.invalidated.wait(timeout: .now() + .milliseconds(250)) == .success)
    r.record("taskCallbacks", taskObserver.snapshot())
    r.record("sessionCallbacks", sessionObserver.snapshot())
}
