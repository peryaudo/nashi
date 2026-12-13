// SPDX-License-Identifier: Apache-2.0
// T3: an observer of the thermal state name for the shared agent receives a post of it with that object.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_t3_thermal_notification_delivery(_ r: Recorder) {
    final class Box: @unchecked Sendable { var count = 0 }
    let box = Box()
    let center = NotificationCenter()
    let token = center.addObserver(forName: ProcessInfo.thermalStateDidChangeNotification, object: ProcessInfo.processInfo, queue: nil) { _ in box.count += 1 }
    center.post(name: ProcessInfo.thermalStateDidChangeNotification, object: ProcessInfo.processInfo)
    center.removeObserver(token)
    r.record("received", box.count)
}
