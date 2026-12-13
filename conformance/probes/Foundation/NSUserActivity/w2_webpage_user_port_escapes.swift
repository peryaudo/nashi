// SPDX-License-Identifier: Apache-2.0
// U-W2: a web URL with user, default port, dot segments and escapes.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_w2_webpage_user_port_escapes(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.webpageURL = URL(string: "https://u@EXAMPLE.com:443/a/../b%20c/?q=%7e&q=")
    r.record("url", a.webpageURL?.absoluteString)
}
