// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_rawValue_of_empty(_ r: Recorder) {
    let options: ISO8601DateFormatter.Options = []
    r.record("rawValue", options.rawValue)
}
