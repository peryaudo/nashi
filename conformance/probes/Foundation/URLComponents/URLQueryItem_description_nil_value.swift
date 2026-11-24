// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_description_nil_value(_ r: Recorder) {
    r.record("description", URLQueryItem(name: "n", value: nil).description)
}
