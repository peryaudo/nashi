// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of description for a whole number (native's "1.0" or another form).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_one(_ r: Recorder) {
    r.record("description", CGFloat(1).description)
}
