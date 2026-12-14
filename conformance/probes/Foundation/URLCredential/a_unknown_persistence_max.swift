// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_a_unknown_persistence_max(_ r: Recorder) {
    let persistence = URLCredential.Persistence(rawValue: UInt.max)
    r.record("constructedPersistence", persistence != nil)
    guard let persistence else { return }
    let credential = URLCredential(user: "archive-user", password: "fixture-password", persistence: persistence)
    let archive = try? NSKeyedArchiver.archivedData(withRootObject: credential, requiringSecureCoding: true)
    r.record("encoded", archive != nil)
    guard let archive else { return }
    let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: URLCredential.self, from: archive)
    r.record("decoded", decoded != nil)
    r.record("returnedPersistence", decoded?.persistence.rawValue)
}
