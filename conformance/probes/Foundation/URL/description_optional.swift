// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_description_optional(_ r: Recorder) {
    let u = URL(string: "http://example.com/a")
    r.record("text", String(describing: u))
}
