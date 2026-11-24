// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of description.
import Foundation
import ProbeKit

func probe_Foundation_Data_description_basic(_ r: Recorder) {
    r.record("description", Data([1, 2, 3, 4, 5]).description)
}
