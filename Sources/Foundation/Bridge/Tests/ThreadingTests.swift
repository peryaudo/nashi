// SPDX-License-Identifier: Apache-2.0

// Tests of the locks, threads, operations and queues on the Nashi target
// (Sources/Foundation/Threading) beside the probes of Foundation/Threading, which judge everything
// a probe can observe: mutual exclusion under load, the rules the code takes between and beyond
// the recorded values, and the calls that end the process. They lie in this target because it
// is the one of Foundation that the package holds; they share its one build of the modules
// (FrameworkBuild.swift).

import Foundation
import XCTest

private let threadPrograms = repository.appendingPathComponent("Sources/Foundation/Threading/Tests/Programs")

final class ThreadingTests: XCTestCase {
    /// Locks under load, conditions, the priority scale and the property on a running thread,
    /// `Thread.exit()`, stack sizes, service levels, queue priorities, block operations,
    /// priority order and barriers, the queue's name and the queue's selectors.
    func testLocksThreadsOperationsAndQueues() throws {
        try expectChecks(70, of: try FrameworkBuild.made().program("Threads", in: threadPrograms))
    }

    /// An unlock by a thread that does not hold the lock is reported and leaves the lock held
    /// (the memo's D2 and "Not probed").
    func testAnUnlockByAnotherThreadIsReportedAndChangesNothing() throws {
        let ended = try executeProgram([try FrameworkBuild.made().program("Threads", in: threadPrograms).path, "unlock-not-held"])
        XCTAssertEqual(ended.status, 0, ended.everything)
        XCTAssertEqual(ended.output, "held by the other: true\n")
        XCTAssertTrue(ended.errors.contains("*** -[NSLock unlock]: <NSLock: 0x"), ended.errors)
    }

    /// Each call that ended the oracle's process ends this one on the precondition of the
    /// memo's "Ended the process", named after the member, and is not an unimplemented member.
    func testTheCallsThatEndedTheProcessEndIt() throws {
        let program = try FrameworkBuild.made().program("Threads", in: threadPrograms)
        for (argument, message) in [
            ("start-twice", "Thread.start(): the thread was started before"),
            ("stack-size-small", "Thread.stackSize: the size must be a multiple of 4096 bytes of at least 16384, not 12288"),
            ("stack-size-odd", "Thread.stackSize: the size must be a multiple of 4096 bytes of at least 16384, not 20000"),
            ("max-count", "OperationQueue.maxConcurrentOperationCount: the count must not be below 0"),
            ("underlying-nonempty", "OperationQueue.underlyingQueue: the queue must hold no operation when it is set"),
            ("add-finished", "OperationQueue.addOperation(_:): the operation is in a queue, executes, or has finished"),
            ("add-twice", "OperationQueue.addOperation(_:): the operation is in a queue, executes, or has finished"),
            ("add-same-in-array", "OperationQueue.addOperations(_:waitUntilFinished:): the operation is in a queue, executes, or has finished"),
            ("add-queued-in-array", "OperationQueue.addOperations(_:waitUntilFinished:): the operation is in a queue, executes, or has finished"),
            ("block-after-finish", "BlockOperation.addExecutionBlock(_:): the operation executes or has finished"),
            ("start-unready", "Operation.start(): the operation is not ready"),
            ("execution-block-read", "BlockOperation.executionBlocks: an element of the array cannot be read"),
        ] {
            let ended = try executeProgram([program.path, argument])
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.contains(message), "\(argument): \(ended.errors)")
            XCTAssertFalse(ended.errors.contains("unimplemented API"), "\(argument): \(ended.errors)")
        }
    }

    /// An operation that keeps its own state and finishes after `start()` returns keeps its
    /// place in a queue until it has finished, and a waiter returns once it has; an operation
    /// in a queue that is started from elsewhere leaves the queue when it finishes.
    func testAnOperationLeavesItsQueueAndItsWaitersWhenItFinishes() throws {
        let program = try FrameworkBuild.made().program("Threads", in: threadPrograms)
        for (argument, output) in [
            ("later-in-queue", "while the first runs: true false 2\nafter: true true 0\n"),
            ("later-wait", "finished: true\n"),
            ("own-state-wait", "finished: true\n"),
            ("started-in-queue", "count: 0\nfinished: true\n"),
        ] {
            let ended = try executeProgram([program.path, argument])
            XCTAssertEqual(ended.status, 0, "\(argument): \(ended.everything)")
            XCTAssertEqual(ended.output, output + "returned from \(argument)\n", argument)
        }
    }
}
