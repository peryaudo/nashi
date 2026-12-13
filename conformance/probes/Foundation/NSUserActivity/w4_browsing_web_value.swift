// SPDX-License-Identifier: Apache-2.0
// U-W4: the value of NSUserActivityTypeBrowsingWeb.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w4_browsing_web_value(_ r: Recorder) {
    r.record("value", NSUserActivityTypeBrowsingWeb)
}
