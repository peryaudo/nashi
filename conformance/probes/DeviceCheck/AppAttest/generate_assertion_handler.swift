// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

private final class Box<Value: Sendable>: @unchecked Sendable {
    private let lock = ProbeLock()
    private var value: Value

    init(_ value: Value) { self.value = value }

    func update(_ body: (inout Value) -> Void) {
        lock.lock()
        defer { lock.unlock() }
        body(&value)
    }

    func read() -> Value {
        lock.lock()
        defer { lock.unlock() }
        return value
    }
}

private struct Outcome: Sendable {
    var returned = false
    var type: String?
    var isDCError: Bool?
    var domain: String?
    var code: Int?
    var userInfoKeys: [String]?
    var description: String?

    init() {}

    init(_ error: any Error) {
        let bridged = error as NSError
        type = String(describing: Swift.type(of: error))
        isDCError = error is DCError
        domain = bridged.domain
        code = bridged.code
        userInfoKeys = bridged.userInfo.keys.sorted()
        description = error.localizedDescription
    }
}

private func write(_ outcome: Outcome?, _ prefix: String, _ r: Recorder) {
    r.record(prefix + "answered", outcome != nil)
    r.record(prefix + "returned", outcome?.returned)
    r.record(prefix + "type", outcome?.type)
    r.record(prefix + "isDCError", outcome?.isDCError)
    r.record(prefix + "domain", outcome?.domain)
    r.record(prefix + "code", outcome?.code)
    r.record(prefix + "userInfoKeys", outcome?.userInfoKeys)
    r.record(prefix + "description", outcome?.description)
}

private struct Call: Sendable {
    var count = 0
    var insideCall = false
    var mainThread: Bool?
    var valueIsNil: Bool?
    var outcome: Outcome?
}

private final class Phase: @unchecked Sendable {
    let caller = Thread.current
    var returned = false

    var isInsideCall: Bool { Thread.current === caller && !returned }
}

@MainActor
func probe_DeviceCheck_AppAttest_generate_assertion_handler(_ r: Recorder) {
    let state = Box(Call())
    let phase = Phase()
    let handler: @Sendable (Data?, (any Error)?) -> Void = { value, error in
        let inside = phase.isInsideCall
        let main = Thread.isMainThread
        let isNil = value == nil
        let outcome = error.map { Outcome($0) }
        state.update {
            $0.count += 1
            $0.insideCall = inside
            $0.mainThread = main
            $0.valueIsNil = isNil
            $0.outcome = outcome
        }
    }
    DCAppAttestService.shared.generateAssertion("unknown-key", clientDataHash: Data(repeating: 7, count: 32),
                                                completionHandler: handler)
    phase.returned = true
    ProbeRunLoop.run(until: { state.read().count > 0 }, timeout: 0.5)
    ProbeRunLoop.run(for: 0.05)
    let call = state.read()
    r.record("calls", call.count)
    r.record("insideCall", call.insideCall)
    r.record("mainThread", call.mainThread)
    r.record("valueIsNil", call.valueIsNil)
    r.record("errorIsNil", call.count > 0 ? call.outcome == nil : nil)
    write(call.outcome, "error.", r)
}
