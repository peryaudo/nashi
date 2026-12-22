// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Tally: @unchecked Sendable {
    private let lock = NSLock()
    private var hits: [String: [Int]] = [:]
    func add(_ key: String, _ value: Int = 0) {
        lock.lock(); defer { lock.unlock() }
        hits[key, default: []].append(value)
    }
    func count(_ key: String) -> Int { list(key).count }
    func list(_ key: String) -> [Int] {
        lock.lock(); defer { lock.unlock() }
        return hits[key] ?? []
    }
    func sorted(_ key: String) -> [Int] { list(key).sorted() }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_cloud_account_notice_from_separate_managers(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        let mine = FileManager()
        let theirs = FileManager()
        let kind = FileManager.UbiquityIdentityDidChangeMessage.self
        let narrow = center.addObserver(of: mine, for: .ubiquityIdentityDidChange) { _ in tally.add("narrow") }
        let wide = center.addObserver(for: kind) { _ in tally.add("wide") }
        center.post(name: kind.name, object: theirs)
        center.post(kind.init(), subject: mine)
        center.post(kind.init())
        r.record("narrow", tally.count("narrow"))
        r.record("wide", tally.count("wide"))
        center.removeObserver(narrow)
        center.removeObserver(wide)
        withExtendedLifetime((mine, theirs)) {}
    }
}
