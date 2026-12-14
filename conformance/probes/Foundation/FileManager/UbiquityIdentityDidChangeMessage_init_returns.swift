// SPDX-License-Identifier: Apache-2.0
// U49: whether value construction returns.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_UbiquityIdentityDidChangeMessage_init_returns(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        _ = FileManager.UbiquityIdentityDidChangeMessage()
        r.record("returned", true)
    }
}
