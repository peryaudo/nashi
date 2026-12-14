// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_remove_time_basis(_ r: Recorder) {
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    let prefix = "nashi_s_remove_time_basis_"

    func make(_ label: String) -> HTTPCookie? {
        HTTPCookie(properties: [
            .name: prefix + label, .value: "1", .domain: "example.com", .path: "/"
        ])
    }

    func stored() -> [HTTPCookie] {
        (storage.cookies ?? []).filter { $0.name.hasPrefix(prefix) }
    }

    // The removal API applies to the entire store.
    guard (storage.cookies ?? []).isEmpty else {
        r.record("isolated_store", false)
        return
    }
    storage.cookieAcceptPolicy = .always
    defer {
        for cookie in stored() { storage.deleteCookie(cookie) }
        storage.cookieAcceptPolicy = originalPolicy
    }

    func driveRunLoop(until date: Date) {
        let timer = Timer(fire: date, interval: 0, repeats: false) { _ in }
        RunLoop.current.add(timer, forMode: .default)
        RunLoop.current.run(until: date)
        timer.invalidate()
    }

    // Start with enough room for both sides of the cutoff within one second.
    let now = Date().timeIntervalSinceReferenceDate
    let second = now.rounded(.down)
    let startSecond = now - second > 0.45 ? second + 1 : second
    let boundary = Date(timeIntervalSinceReferenceDate: startSecond)
    if startSecond > second {
        driveRunLoop(until: boundary.addingTimeInterval(0.05))
    }

    guard let early = make("early"), let delayed = make("delayed") else {
        r.record("created_before_cutoff", false)
        return
    }
    storage.setCookie(early)
    let before = Date()
    let cutoff = before.addingTimeInterval(0.05)
    let resume = cutoff.addingTimeInterval(0.05)
    let end = boundary.addingTimeInterval(1)
    guard before >= boundary, resume < end else {
        r.record("timing_window", false)
        return
    }
    driveRunLoop(until: resume)

    guard Date() > cutoff, let late = make("late") else {
        r.record("created_after_cutoff", false)
        return
    }
    storage.setCookie(delayed)
    storage.setCookie(late)
    guard Date() < end else {
        r.record("timing_window", false)
        return
    }
    r.record("before", stored().map { String($0.name.dropFirst(prefix.count)) }.sorted())
    storage.removeCookies(since: cutoff)
    r.record("after", stored().map { String($0.name.dropFirst(prefix.count)) }.sorted())
}
