// SPDX-License-Identifier: Apache-2.0
// The program Messages: what the probes of Foundation/NotificationCenterMessages do not
// observe of the typed messages on the Nashi target (the memo's "Not probed"): a buffer of no
// or of a negative size, and an iterator that is released. It prints one line for every check
// that fails and, last, the number of checks made, which the test states. With "offmain" it
// posts from a second thread to an observer of the main actor, which ends the process.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what)")
    }
}

final class Box: @unchecked Sendable {}

struct Later: NotificationCenter.AsyncMessage {
    typealias Subject = Box
    nonisolated(unsafe) static var made = 0
    static var name: Notification.Name { Notification.Name("test.later") }
    static func makeMessage(_ notification: Notification) -> Later? {
        made += 1
        return Later()
    }
}

struct Now: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("test.now") }
    @MainActor static func makeMessage(_ notification: Notification) -> Now? { Now() }
}

let center = NotificationCenter()

if CommandLine.arguments.dropFirst().first == "offmain" {
    let token = center.addObserver(for: Now.self) { _ in print("delivered") }
    center.post(name: Now.name, object: nil)
    fflush(stdout)
    let thread = Thread { center.post(name: Now.name, object: nil) }
    thread.start()
    while !thread.isFinished {
        usleep(1000)
    }
    withExtendedLifetime(token) {}
    exit(0)
}

// A message that arrives while no call of `next` waits for it is not kept.
for limit in [0, -1, Int.min] {
    let messages = center.messages(for: Later.self, bufferSize: limit)
    let consumer = Task.detached { () -> Bool in
        var iterator = messages.makeAsyncIterator()
        center.post(Later())
        return await iterator.next(isolation: nil) == nil
    }
    try await Task.sleep(nanoseconds: 100_000_000)
    consumer.cancel()
    let ended = await consumer.value
    check(ended, "bufferSize \(limit) keeps no message")
}

// A released iterator observes no more.
Later.made = 0
let messages = center.messages(for: Later.self)
do {
    let iterator = messages.makeAsyncIterator()
    center.post(name: Later.name, object: nil)
    withExtendedLifetime(iterator) {}
}
check(Later.made == 1, "an iterator observes: \(Later.made)")
center.post(name: Later.name, object: nil)
check(Later.made == 1, "a released iterator does not observe: \(Later.made)")

print("checks: \(checks)")
