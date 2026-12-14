// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_setVolatileDomain(_ r: Recorder) {
    let member: (UserDefaults) -> ([String : Any], String) -> Void = UserDefaults.setVolatileDomain(_:forName:)
    _ = member
    r.record("compiled", true)
}
