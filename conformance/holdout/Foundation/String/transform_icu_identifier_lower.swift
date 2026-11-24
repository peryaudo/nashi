// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_icu_identifier_lower(_ r: Recorder) {
    r.record("value", "MIXED Case".applyingTransform(StringTransform("Any-Lower"), reverse: false))
}
