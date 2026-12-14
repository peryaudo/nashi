// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_objc_class_name(_ r: Recorder) {
    r.record("name", NSStringFromClass(URLProtocol.self))
}
