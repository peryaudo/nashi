// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

@MainActor
func probe_DeviceCheck_AppAttest_error_code_numbers(_ r: Recorder) {
    r.record("domain", DCErrorDomain)
    r.record("errorDomain", DCError.errorDomain)
    r.record("cases", [
        DCError.Code.unknownSystemFailure.rawValue,
        DCError.Code.featureUnsupported.rawValue,
        DCError.Code.invalidInput.rawValue,
        DCError.Code.invalidKey.rawValue,
        DCError.Code.serverUnavailable.rawValue,
    ])
    r.record("accessors", [
        DCError.unknownSystemFailure.rawValue,
        DCError.featureUnsupported.rawValue,
        DCError.invalidInput.rawValue,
        DCError.invalidKey.rawValue,
        DCError.serverUnavailable.rawValue,
    ])
}
