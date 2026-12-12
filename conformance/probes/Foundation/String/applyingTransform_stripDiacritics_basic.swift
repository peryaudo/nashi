// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_applyingTransform_stripDiacritics_basic(_ r: Recorder) {
    r.record("value", "café Zoë".applyingTransform(StringTransform.stripDiacritics, reverse: false))
}
