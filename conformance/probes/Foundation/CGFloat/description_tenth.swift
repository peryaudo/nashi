// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether description gives the shortest text that reads back as the value.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_tenth(_ r: Recorder) {
    r.record("description", CGFloat(0.1).description)
}
