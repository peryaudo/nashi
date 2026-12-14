// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_volatileDomainNames(_ r: Recorder) {
    let member: KeyPath<UserDefaults, [String]> = \UserDefaults.volatileDomainNames
    _ = member
    r.record("compiled", true)
}
