// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_standard_identity(_ r: Recorder) {
    r.record("same", UserDefaults.standard === UserDefaults.standard)
}
