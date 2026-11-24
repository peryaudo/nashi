// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_capitalized_basic(_ r: Recorder) {
    r.record("value", "hello world".capitalized)
}
