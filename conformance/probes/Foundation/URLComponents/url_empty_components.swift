// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_url_empty_components(_ r: Recorder) {
    let c = URLComponents()
    r.record("urlIsNil", c.url == nil)
    r.record("absoluteString", c.url?.absoluteString)
}
