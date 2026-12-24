// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

private func references() {
    let _: () -> String = { DCErrorDomain }
    let _: () -> String = { DCError.errorDomain }
    let _: () -> DCError.Code = { DCError.Code.unknownSystemFailure }
    let _: () -> DCError.Code = { DCError.Code.featureUnsupported }
    let _: () -> DCError.Code = { DCError.Code.invalidInput }
    let _: () -> DCError.Code = { DCError.Code.invalidKey }
    let _: () -> DCError.Code = { DCError.Code.serverUnavailable }
    let _: () -> DCError.Code = { DCError.unknownSystemFailure }
    let _: () -> DCError.Code = { DCError.featureUnsupported }
    let _: () -> DCError.Code = { DCError.invalidInput }
    let _: () -> DCError.Code = { DCError.invalidKey }
    let _: () -> DCError.Code = { DCError.serverUnavailable }
    let _: (Int) -> DCError.Code? = { DCError.Code(rawValue: $0) }
    let _: (DCError.Code) -> Int = { $0.rawValue }
    let _: (DCError.Code) -> DCError = { DCError($0) }
    let _: (DCError.Code, [String: Any]) -> DCError = { DCError($0, userInfo: $1) }
    let _: (DCError) -> DCError.Code = { $0.code }
    let _: (DCError) -> Int = { $0.errorCode }
    let _: (DCError) -> [String: Any] = { $0.userInfo }
    let _: (DCError) -> [String: Any] = { $0.errorUserInfo }
}

@MainActor
func probe_DeviceCheck_AppAttest_compile_error_members(_ r: Recorder) {
    references()
    r.record("compiles", true)
}
