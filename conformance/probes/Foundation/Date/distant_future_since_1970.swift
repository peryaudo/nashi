// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_distant_future_since_1970(_ r: Recorder) {
    r.record("since1970", Date.distantFuture.timeIntervalSince1970)
}
