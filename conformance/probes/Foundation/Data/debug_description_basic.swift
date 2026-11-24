// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of debugDescription.
import Foundation
import ProbeKit

func probe_Foundation_Data_debug_description_basic(_ r: Recorder) {
    r.record("debugDescription", Data([1, 2, 3, 4, 5]).debugDescription)
}
