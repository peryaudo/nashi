// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_a_restore_persistence_int_max_minus_one(_ r: Recorder) {
    let rawValue = UInt(Int.max) - 1
    let persistence = URLCredential.Persistence(rawValue: rawValue)
    r.record("constructedPersistence", persistence != nil)
    guard let persistence else { return }
    let value = URLCredential(user: "archive-user", password: "fixture-password", persistence: persistence)
    let archive = try? NSKeyedArchiver.archivedData(withRootObject: value, requiringSecureCoding: true)
    r.record("archived", archive != nil)
    guard let archive else { return }
    let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: URLCredential.self, from: archive)
    r.record("decoded", decoded != nil)
    guard let decoded else { return }
    r.record("returnedPersistence", String(decoded.persistence.rawValue))
}
