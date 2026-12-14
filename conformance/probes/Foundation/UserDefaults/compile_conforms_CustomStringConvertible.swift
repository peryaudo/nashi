// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func requireConformance<T: CustomStringConvertible>(_ type: T.Type) {}

func probe_Foundation_UserDefaults_compile_conforms_CustomStringConvertible(_ r: Recorder) {
    _ = requireConformance(UserDefaults.self)
    r.record("compiled", true)
}
