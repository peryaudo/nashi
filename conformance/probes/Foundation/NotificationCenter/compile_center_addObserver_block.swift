// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_center_addObserver_block(_ r: Recorder) {
    let f: (NotificationCenter) -> (NSNotification.Name?, Any?, OperationQueue?, @escaping @Sendable (Notification) -> Void) -> any NSObjectProtocol = NotificationCenter.addObserver(forName:object:queue:using:)
    _ = f
    r.record("compiled", true)
}
