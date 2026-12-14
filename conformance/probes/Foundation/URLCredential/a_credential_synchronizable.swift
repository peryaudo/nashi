// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_a_credential_synchronizable(_ r: Recorder) {
    let original = URLCredential(user: "u", password: "p", persistence: .synchronizable)
    do {
        let archive = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        r.record("archived", true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: URLCredential.self, from: archive)
        r.record("decoded", decoded != nil)
        if let value = decoded {
            r.record("user", value.user)
            r.record("password", value.password)
            r.record("hasPassword", value.hasPassword)
            r.record("persistence", value.persistence.rawValue)
            r.record("equal", value == original)
        }
    } catch {
        let failure = error as NSError
        r.record("errorDomain", failure.domain)
        r.record("errorCode", failure.code)
    }
}
