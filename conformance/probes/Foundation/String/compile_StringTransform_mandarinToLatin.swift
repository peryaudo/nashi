// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_StringTransform_mandarinToLatin(_ r: Recorder) {
    let _: () -> StringTransform = { StringTransform.mandarinToLatin }
    r.record("compiled", true)
}
