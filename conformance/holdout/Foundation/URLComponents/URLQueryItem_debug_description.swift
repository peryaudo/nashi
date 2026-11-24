// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_debug_description(_ r: Recorder) {
    r.record("debugDescription", URLQueryItem(name: "n", value: "v").debugDescription)
}
