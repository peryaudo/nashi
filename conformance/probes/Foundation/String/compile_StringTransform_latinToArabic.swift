// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_StringTransform_latinToArabic(_ r: Recorder) {
    let _: () -> StringTransform = { StringTransform.latinToArabic }
    r.record("compiled", true)
}
