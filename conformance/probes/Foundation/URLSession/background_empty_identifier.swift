// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_background_empty_identifier(_ r: Recorder) {
    r.record("beforeCall", true)
    let config = URLSessionConfiguration.background(withIdentifier: "")
    r.record("identifier", config.identifier)
}
