// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_can_init_base(_ r: Recorder) {
    let request = URLRequest(url: URL(string: "https://example.invalid/resource")!)
    r.record("canInit", URLProtocol.canInit(with: request))
}
