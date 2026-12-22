// SPDX-License-Identifier: Apache-2.0

import Foundation
import Dispatch

private final class Observer: NSObject {
    let action: (Progress, Bool) -> Void

    init(_ action: @escaping (Progress, Bool) -> Void) {
        self.action = action
        super.init()
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        let prior = change?[.notificationIsPriorKey] as? Bool ?? false
        action(object as! Progress, prior)
    }
}

private func observing(_ progress: Progress, _ key: String, options: NSKeyValueObservingOptions = [.prior, .new],
                       action: @escaping (Progress, Bool) -> Void, work: () -> Void) {
    let observer = Observer(action)
    progress.addObserver(observer, forKeyPath: key, options: options, context: nil)
    defer { progress.removeObserver(observer, forKeyPath: key) }
    work()
}

// Reading from another thread must complete even while the mutating thread
// waits inside a prior or subsequent observation callback.
private func readDuringCallback(_ progress: Progress) {
    let read = DispatchSemaphore(value: 0)
    DispatchQueue.global().async {
        _ = progress.completedUnitCount
        _ = progress.fractionCompleted
        read.signal()
    }
    precondition(read.wait(timeout: .now() + 2) == .success, "callback held the Progress tree lock")
}

private final class HandlerCapture: Sendable {
    let progress: Progress
    let released: DispatchSemaphore

    init(progress: Progress, released: DispatchSemaphore) {
        self.progress = progress
        self.released = released
    }

    deinit {
        readDuringCallback(progress)
        released.signal()
    }
}

private func capturingHandler(progress: Progress, released: DispatchSemaphore) -> @Sendable () -> Void {
    let capture = HandlerCapture(progress: progress, released: released)
    return { withExtendedLifetime(capture) {} }
}

nonisolated(unsafe) private var checks = 0

private func check(_ condition: Bool, _ message: String) {
    precondition(condition, message)
    checks += 1
}

do {
    let parent = Progress.discreteProgress(totalUnitCount: 10)
    let child = Progress(totalUnitCount: 10, parent: parent, pendingUnitCount: 4)
    var nested = false
    observing(child, "completedUnitCount", options: [.new], action: { progress, _ in
        if progress.completedUnitCount == 5 {
            precondition(parent.completedUnitCount == 0 && parent.fractionCompleted == 0)
            nested = true
            progress.completedUnitCount = 10
            precondition(parent.completedUnitCount == 4 && parent.fractionCompleted == 0.2)
        }
    }) {
        child.completedUnitCount = 5
    }
    check(nested && child.completedUnitCount == 10 && parent.completedUnitCount == 4
          && parent.fractionCompleted == 0.4, "post-change observer credited the child once")
}

do {
    let parent = Progress.discreteProgress(totalUnitCount: 10)
    let child = Progress(totalUnitCount: 10, parent: parent, pendingUnitCount: 4)
    var nested = false
    observing(child, "completedUnitCount", action: { progress, prior in
        if prior && !nested {
            nested = true
            progress.totalUnitCount = 20
        }
    }) {
        child.completedUnitCount = 5
    }
    check(nested && child.totalUnitCount == 20 && child.completedUnitCount == 5
          && parent.completedUnitCount == 0 && parent.fractionCompleted == 0.1,
          "prior observer's total survived the completed-count assignment")
}

do {
    let parent = Progress.discreteProgress(totalUnitCount: 10)
    let child = Progress(totalUnitCount: 10, parent: parent, pendingUnitCount: 4)
    var nested = false
    observing(parent, "fractionCompleted", action: { _, prior in
        if prior && !nested {
            nested = true
            child.completedUnitCount = 10
        }
    }) {
        child.completedUnitCount = 5
    }
    check(nested && child.completedUnitCount == 10 && parent.completedUnitCount == 4
          && parent.fractionCompleted == 0.4, "parent prior observer credited the child once")
}

do {
    let parent = Progress.discreteProgress(totalUnitCount: 10)
    let child = Progress(totalUnitCount: 10, parent: parent, pendingUnitCount: 4)
    var nested = false
    observing(parent, "fractionCompleted", action: { _, prior in
        if prior && !nested {
            nested = true
            child.completedUnitCount = 5
        }
    }) {
        child.completedUnitCount = 10
    }
    check(nested && child.completedUnitCount == 5 && parent.completedUnitCount == 4
          && parent.fractionCompleted == 0.2, "rewinding in a prior callback preserved the completion credit")
}

do {
    let parent = Progress.discreteProgress(totalUnitCount: 10)
    let child = Progress.discreteProgress(totalUnitCount: 1)
    child.completedUnitCount = 1
    var callbacks = 0
    observing(parent, "completedUnitCount", action: { progress, _ in
        readDuringCallback(progress)
        callbacks += 1
    }) {
        parent.becomeCurrent(withPendingUnitCount: 3)
        parent.resignCurrent()
        parent.addChild(child, withPendingUnitCount: 4)
    }
    check(callbacks == 4 && parent.completedUnitCount == 7,
          "resigning and explicit attachment notify without the tree lock")
}

do {
    let progress = Progress.discreteProgress(totalUnitCount: 10)
    var callbacks = 0
    observing(progress, "cancelled", action: { progress, _ in
        readDuringCallback(progress)
        callbacks += 1
    }) {
        observing(progress, "paused", action: { progress, _ in
            readDuringCallback(progress)
            callbacks += 1
        }) {
            progress.cancel()
            progress.pause()
            progress.resume()
        }
    }
    check(callbacks == 6 && progress.isCancelled && !progress.isPaused,
          "state handlers notify without the tree lock")
}

do {
    let progress = Progress.discreteProgress(totalUnitCount: 10)
    progress.kind = .file
    var callbacks = 0
    observing(progress, "localizedDescription", action: { progress, _ in
        readDuringCallback(progress)
        callbacks += 1
    }) {
        progress.setUserInfoObject(Progress.FileOperationKind.copying, forKey: .fileOperationKindKey)
        progress.setUserInfoObject(nil, forKey: .fileOperationKindKey)
    }
    check(callbacks == 4 && progress.fileOperationKind == nil,
          "user-info notifications release the tree lock")
}

do {
    let progress = Progress.discreteProgress(totalUnitCount: 10)
    let other = Progress.discreteProgress(totalUnitCount: 10)
    let handlers: [ReferenceWritableKeyPath<Progress, (@Sendable () -> Void)?>] = [
        \.cancellationHandler, \.pausingHandler, \.resumingHandler
    ]
    for handler in handlers {
        let released = DispatchSemaphore(value: 0)
        progress[keyPath: handler] = capturingHandler(progress: other, released: released)
        progress[keyPath: handler] = {}
        check(released.wait(timeout: .now() + 2) == .success,
              "replaced handler released its capture without the tree lock")
    }
}

do {
    let parent = Progress.discreteProgress(totalUnitCount: 7)
    let totals: [Int64] = [1000003, 1000005, 1000007, 1000009, 1000011, 1000013, 1000015]
    let children = totals.map { Progress(totalUnitCount: $0, parent: parent, pendingUnitCount: 1) }
    for (child, total) in zip(children, totals) {
        child.completedUnitCount = total / 2
    }
    check(parent.fractionCompleted.bitPattern == 0x3fdffffde72071aa,
          "weighted accumulation returned to an exact ratio after fixed-point truncation")
}

do {
    let parent = Progress.discreteProgress(totalUnitCount: 2)
    let first = Progress(totalUnitCount: 3037000501, parent: parent, pendingUnitCount: 1)
    let second = Progress(totalUnitCount: 3037000503, parent: parent, pendingUnitCount: 1)
    first.completedUnitCount = first.totalUnitCount / 2
    second.completedUnitCount = second.totalUnitCount / 2
    first.completedUnitCount = first.totalUnitCount
    second.completedUnitCount = second.totalUnitCount
    check(parent.completedUnitCount == 2 && parent.isFinished && parent.fractionCompleted == 1
          && parent.localizedDescription == "100% completed",
          "two-child completion recovered from denominator-product overflow")
}

// Answers a request with three bytes of an expected three.
private final class ThreeBytes: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        let response = URLResponse(url: request.url!, mimeType: nil, expectedContentLength: 3, textEncodingName: nil)
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data([1, 2, 3]))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}

private final class Flag: @unchecked Sendable {
    var observed = false
    var blocked = false
}

do {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [ThreeBytes.self]
    let session = URLSession(configuration: configuration)
    let done = DispatchSemaphore(value: 0)
    let task = session.dataTask(with: URL(string: "nashi-test://three")!) { _, _, _ in done.signal() }
    let flag = Flag()
    let observer = Observer { _, _ in
        guard !flag.blocked else { return }
        flag.observed = true
        let read = DispatchSemaphore(value: 0)
        DispatchQueue.global().async {
            _ = task.progress
            read.signal()
        }
        flag.blocked = read.wait(timeout: .now() + 2) != .success
    }
    let progress = task.progress
    progress.addObserver(observer, forKeyPath: "fractionCompleted", options: [], context: nil)
    task.resume()
    check(done.wait(timeout: .now() + 5) == .success && flag.observed && !flag.blocked,
          "task.progress is readable while an observer of it runs")
    progress.removeObserver(observer, forKeyPath: "fractionCompleted")
    session.invalidateAndCancel()
}

print("checks: \(checks)")
