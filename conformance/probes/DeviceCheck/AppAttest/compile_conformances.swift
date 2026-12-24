// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

private func references() {
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(DCAppAttestService.self)
    requireCVarArg(DCDevice.self)
    func requireDebug<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireDebug(DCAppAttestService.self)
    requireDebug(DCDevice.self)
    func requireDescription<T: CustomStringConvertible>(_: T.Type) {}
    requireDescription(DCAppAttestService.self)
    requireDescription(DCDevice.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(DCAppAttestService.self)
    requireNSObjectProtocol(DCDevice.self)
    func requireCustomNSError<T: CustomNSError>(_: T.Type) {}
    requireCustomNSError(DCError.self)
    func requireError<T: Error>(_: T.Type) {}
    requireError(DCError.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(DCAppAttestService.self)
    requireEquatable(DCDevice.self)
    requireEquatable(DCError.self)
    requireEquatable(DCError.Code.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(DCAppAttestService.self)
    requireHashable(DCDevice.self)
    requireHashable(DCError.self)
    requireHashable(DCError.Code.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(DCError.self)
    requireSendable(DCError.Code.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(DCError.self)
    requireSendableMetatype(DCError.Code.self)
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    requireBitwiseCopyable(DCError.Code.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(DCError.Code.self)
}

@MainActor
func probe_DeviceCheck_AppAttest_compile_conformances(_ r: Recorder) {
    references()
    r.record("compiles", true)
}
