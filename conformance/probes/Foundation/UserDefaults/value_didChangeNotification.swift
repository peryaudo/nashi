// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_value_didChangeNotification(_ r: Recorder) {
    r.record("value", UserDefaults.didChangeNotification.rawValue)
}
