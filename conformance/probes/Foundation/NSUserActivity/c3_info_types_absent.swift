// SPDX-License-Identifier: Apache-2.0
// U-C3: whether the probe app lists NSUserActivityTypes, the state in which init() is called.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c3_info_types_absent(_ r: Recorder) {
    let types = Bundle.main.object(forInfoDictionaryKey: "NSUserActivityTypes")
    r.record("absent", types == nil)
}
