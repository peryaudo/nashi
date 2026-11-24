// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_appending_basic(_ r: Recorder) {
    r.record("value", "Error: ".appending("disk full"))
}
