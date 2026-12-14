// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_StringTransform_latinToHiragana(_ r: Recorder) {
    let _: () -> StringTransform = { StringTransform.latinToHiragana }
    r.record("compiled", true)
}
