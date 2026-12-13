// SPDX-License-Identifier: Apache-2.0
// T3: an observer of one of the two names receives no post of the other.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_t3_notification_names_separate(_ r: Recorder) {
    final class Box: @unchecked Sendable { var thermal = 0; var power = 0 }
    let box = Box()
    let center = NotificationCenter()
    let thermal = center.addObserver(forName: ProcessInfo.thermalStateDidChangeNotification, object: nil, queue: nil) { _ in box.thermal += 1 }
    let power = center.addObserver(forName: Notification.Name.NSProcessInfoPowerStateDidChange, object: nil, queue: nil) { _ in box.power += 1 }
    center.post(name: ProcessInfo.thermalStateDidChangeNotification, object: nil)
    r.record("after_thermal", [box.thermal, box.power])
    center.removeObserver(thermal)
    center.removeObserver(power)
}
