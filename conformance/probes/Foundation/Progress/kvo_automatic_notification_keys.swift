// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_kvo_automatic_notification_keys(_ r: Recorder) {
    for key in ["completedUnitCount", "fractionCompleted", "cancellable", "throughput", "customUnknownKey"] {
        r.record(key, Progress.automaticallyNotifiesObservers(forKey: key))
    }
}
