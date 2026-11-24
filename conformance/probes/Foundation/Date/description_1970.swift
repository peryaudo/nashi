// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_1970(_ r: Recorder) {
    r.record("description", Date(timeIntervalSince1970: 0).description)
}
