// SPDX-License-Identifier: Apache-2.0
// Grouped priority inputs from the Threading memo (A4 and A5).
// For S4 inputs, record only whether an unexpected result was observed.
import Foundation
import ProbeKit

private final class Observations: @unchecked Sendable {
    private let condition = NSCondition()
    private var pending: Int
    private var steps: [Int?]
    private var unexpected: [Bool]

    init(stepCount: Int, flagCount: Int) {
        pending = stepCount + flagCount
        steps = Array(repeating: nil, count: stepCount)
        unexpected = Array(repeating: false, count: flagCount)
    }

    func observeStep(_ step: Int, at index: Int) {
        condition.lock()
        steps[index] = step
        finishedObservation()
        condition.unlock()
    }

    func observeFlag(_ flag: Bool, at index: Int) {
        condition.lock()
        unexpected[index] = flag
        finishedObservation()
        condition.unlock()
    }

    private func finishedObservation() {
        pending -= 1
        condition.signal()
    }

    func snapshot(until deadline: Date) -> (steps: [Int?], unexpected: [Bool]) {
        condition.lock()
        defer { condition.unlock() }
        while pending > 0 && condition.wait(until: deadline) {}
        return (steps, unexpected)
    }
}

func probe_Foundation_Threading_a5_priority_instance_observed_steps(_ r: Recorder) {
    // S4 identifies these four inputs as step 4, including the half-step.
    let flagInputs = [3.5 / 62.0, 0.06, 4.0 / 62.0, 0.07]
    let stepInputs = [4.5 / 62.0, 5.0 / 62.0, 0.08, 5.5 / 62.0, 0.09, 6.0 / 62.0]
    let observations = Observations(stepCount: stepInputs.count, flagCount: flagInputs.count)

    let stepThreads = stepInputs.enumerated().map { index, input in
        let thread = Thread {
            let step = Int((Thread.threadPriority() * 62.0).rounded())
            observations.observeStep(step, at: index)
        }
        thread.threadPriority = input
        return thread
    }
    let flagThreads = flagInputs.enumerated().map { index, input in
        let thread = Thread {
            let step = (Thread.threadPriority() * 62.0).rounded()
            observations.observeFlag(step != 4.0, at: index)
        }
        thread.threadPriority = input
        return thread
    }
    let deadline = Date(timeIntervalSinceNow: 0.6)
    for thread in stepThreads + flagThreads {
        thread.start()
    }
    let snapshot = observations.snapshot(until: deadline)
    r.record("stepInputs", stepInputs)
    r.record("steps", snapshot.steps)
    r.record("step4Inputs", flagInputs)
    r.record("step4Unexpected", snapshot.unexpected)
}
