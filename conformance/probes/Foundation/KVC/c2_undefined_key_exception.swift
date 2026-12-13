// SPDX-License-Identifier: Apache-2.0
// C2: the raw value of NSExceptionName.undefinedKeyException.
import Foundation
import ProbeKit

func probe_Foundation_KVC_c2_undefined_key_exception(_ r: Recorder) {
    r.record("raw", NSExceptionName.undefinedKeyException.rawValue)
}
