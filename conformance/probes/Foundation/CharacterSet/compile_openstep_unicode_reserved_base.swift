// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_compile_openstep_unicode_reserved_base(_ r: Recorder) {
    r.record("value", Int(NSOpenStepUnicodeReservedBase))
}
