// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Context_raw_values(_ r: Recorder) {
    let contexts: [Formatter.Context] = [.unknown, .dynamic, .standalone, .listItem, .beginningOfSentence, .middleOfSentence]
    r.record("rawValues", contexts.map { $0.rawValue })
}
