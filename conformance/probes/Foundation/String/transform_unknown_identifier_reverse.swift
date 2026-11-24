// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_unknown_identifier_reverse(_ r: Recorder) {
    r.record("value", "text".applyingTransform(StringTransform("Nashi-AlsoMissing"), reverse: true))
}
