// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_s_remove_whole_second(_ r: Recorder) {
    let storage = HTTPCookieStorage.shared
    let originalPolicy = storage.cookieAcceptPolicy
    let prefix = "nashi_s_remove_whole_second_"

    func make(_ label: String) -> HTTPCookie? {
        HTTPCookie(properties: [
            .name: prefix + label, .value: "1", .domain: "example.com", .path: "/"
        ])
    }

    func recordStored(_ key: String) {
        let names = (storage.cookies ?? []).filter { $0.name.hasPrefix(prefix) }
        r.record(key, names.map { String($0.name.dropFirst(prefix.count)) }.sorted())
    }

    // The removal API applies to the entire store.
    guard (storage.cookies ?? []).isEmpty else {
        r.record("isolated_store", false)
        return
    }
    storage.cookieAcceptPolicy = .always
    defer {
        for cookie in storage.cookies ?? [] where cookie.name.hasPrefix(prefix) {
            storage.deleteCookie(cookie)
        }
        storage.cookieAcceptPolicy = originalPolicy
    }

    guard let early = make("early"), let delayed = make("delayed") else {
        r.record("created_before_boundary", false)
        return
    }
    storage.setCookie(early)
    let before = Date()
    let second = before.timeIntervalSinceReferenceDate.rounded(.down)
    let boundary = Date(timeIntervalSinceReferenceDate: second + 1)
    let timer = Timer(fire: boundary, interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: .default)
    RunLoop.current.run(until: boundary)
    timer.invalidate()
    let after = Date()
    guard after > boundary, after < boundary.addingTimeInterval(1),
          let late = make("late") else {
        r.record("created_after_boundary", false)
        return
    }
    storage.setCookie(delayed)
    storage.setCookie(late)
    recordStored("before")

    // Apply decreasing cutoffs to the same fixture so removal is monotonic.
    storage.removeCookies(since: boundary.addingTimeInterval(after.timeIntervalSince(boundary) / 2))
    recordStored("above_boundary")
    storage.removeCookies(since: boundary)
    recordStored("at_boundary")
    storage.removeCookies(since: before.addingTimeInterval(boundary.timeIntervalSince(before) / 2))
    recordStored("below_boundary")
}
