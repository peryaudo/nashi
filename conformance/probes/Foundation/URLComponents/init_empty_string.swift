// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_empty_string(_ r: Recorder) {
    let c = URLComponents()
    r.record("string", c.string)
}
