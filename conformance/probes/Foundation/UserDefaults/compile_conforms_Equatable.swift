// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func requireConformance<T: Equatable>(_ type: T.Type) {}

func probe_Foundation_UserDefaults_compile_conforms_Equatable(_ r: Recorder) {
    _ = requireConformance(UserDefaults.self)
    r.record("compiled", true)
}
