// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_debug_description_empty(_ r: Recorder) {
    r.record("debugDescription", URLComponents().debugDescription)
}
