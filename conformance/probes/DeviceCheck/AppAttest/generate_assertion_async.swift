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

@MainActor
private func outcome(within seconds: TimeInterval, of operation: @escaping @Sendable () async throws -> Void) -> Outcome? {
    let answer = Box<Outcome?>(nil)
    Task.detached {
        do {
            try await operation()
            var outcome = Outcome()
            outcome.returned = true
            answer.update { $0 = outcome }
        } catch {
            let outcome = Outcome(error)
            answer.update { $0 = outcome }
        }
    }
    ProbeRunLoop.run(until: { answer.read() != nil }, timeout: seconds)
    return answer.read()
}

@MainActor
func probe_DeviceCheck_AppAttest_generate_assertion_async(_ r: Recorder) {
    let empty = outcome(within: 0.4) {
        _ = try await DCAppAttestService.shared.generateAssertion("", clientDataHash: Data())
    }
    write(empty, "empty.", r)
    let unknown = outcome(within: 0.4) {
        _ = try await DCAppAttestService.shared.generateAssertion("unknown-key", clientDataHash: Data(repeating: 7, count: 32))
    }
    write(unknown, "unknown.", r)
}
